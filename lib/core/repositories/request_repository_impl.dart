import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../deleted_listings.dart';
import '../expiry_sweep.dart';
import '../geo.dart';
import '../models/notification_model.dart';
import '../models/request_model.dart';
import '../pagination.dart';
import 'listing_cascade.dart';
import 'notification_repository.dart';
import 'request_repository.dart';

/// One feed sub-query with its live first page plus older cursor
/// pages fetched on demand. [retained] holds documents fetched by
/// load-more and documents pushed out of the live page by newer
/// arrivals, so scrolling never loses a card mid-session.
class _FeedQuery {
  _FeedQuery(this.base, this.pageSize);

  final Query<Map<String, dynamic>> base;
  final int pageSize;
  List<RequestModel> live = const [];
  final Map<String, RequestModel> retained = {};
  DocumentSnapshot<Map<String, dynamic>>? cursor;
  bool exhausted = false;
  bool answered = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? sub;

  Query<Map<String, dynamic>> get _ordered =>
      base.orderBy('createdAt', descending: true);

  Iterable<RequestModel> get docs => [...retained.values, ...live];
}

class RequestRepositoryImpl implements RequestRepository {
  final _db = FirebaseFirestore.instance;

  // Own legacy listings already queued for the backfill this
  // session (see _migrateOwnLegacy).
  static final _migratedIds = <String>{};

  // Shared feed state: every watchRequests() caller (home, My
  // Listings, moderation, detail similar-listings) listens to the
  // same broadcast stream, so load-more pages fetched for the home
  // feed are visible everywhere and sub-queries run once.
  StreamController<List<RequestModel>>? _controller;
  final Map<String, _FeedQuery> _queries = {};
  final Map<String, StreamSubscription<dynamic>> _auxSubs = {};
  Set<String> _memberCommunityIds = {};
  bool _isAdmin = false;
  String _feedUid = '';
  // First emission waits for every initial sub-query (public,
  // legacy, own) to answer or fail: emitting the empty/partial
  // merge first flashed an empty feed, dropped deep links whose
  // listing lived in a slower sub-query, and made `.first`
  // consumers (notification routing) see an empty list.
  int _initialPending = 0;
  bool _initialDone = false;
  bool _loadingMore = false;
  List<RequestModel> _lastEmitted = const [];

  @override
  bool get hasMoreRequests => _queries.values.any((q) => !q.exhausted);

  void _emit() {
    final controller = _controller;
    if (controller == null || controller.isClosed || !_initialDone) {
      return;
    }
    final merged = mergePaged(
      _queries.values.map((q) => q.docs),
      idOf: (r) => r.id,
      createdAtOf: (r) => r.createdAt,
    ).where((r) =>
        !DeletedListings.contains(r.id) &&
        listingVisibleTo(r,
            uid: _feedUid,
            memberCommunityIds: _memberCommunityIds,
            isAdmin: _isAdmin));
    _lastEmitted = merged.toList();
    controller.add(_lastEmitted);
  }

  void _listenQuery(String key, _FeedQuery query, {bool initial = false}) {
    _queries[key] = query;
    query.sub = query._ordered.limit(query.pageSize).snapshots().listen(
      (snap) {
        final next = snap.docs
            .map((d) => RequestModel.fromJson(d.data(), id: d.id))
            .toList();
        // Keep cards pushed out of the live page by newer
        // arrivals; a non-full page means absences are deletions.
        for (final pushed in pushedOutOfLivePage(query.live, next,
            pageSize: query.pageSize, idOf: (r) => r.id)) {
          query.retained[pushed.id] = pushed;
        }
        query.live = next;
        if (snap.docs.isNotEmpty && query.cursor == null) {
          query.cursor = snap.docs.last;
        }
        if (snap.docs.length < query.pageSize) query.exhausted = true;
        if (key == 'own') _migrateOwnLegacy(snap.docs);
        if (initial && !query.answered) {
          query.answered = true;
          if (--_initialPending <= 0) _initialDone = true;
        }
        _emit();
      },
      // Keep last good results; other sub-queries still flow. An
      // initial failure still counts as answered so the feed can
      // emit what it has instead of loading forever.
      onError: (_) {
        query.exhausted = true;
        if (initial && !query.answered) {
          query.answered = true;
          if (--_initialPending <= 0) _initialDone = true;
        }
        _emit();
      },
    );
  }

  /// Feed = union of rules-compatible queries. Firestore rules are
  /// not filters: a list query must be provably readable for every
  /// document it could return, so one unfiltered query would be
  /// denied wholesale once community-only listings exist. Instead:
  ///   * public listings (visibility == 'public'),
  ///   * legacy listings with no community (communityId == '';
  ///     pre-visibility documents are public by definition),
  ///   * my own listings (ownerId == me, any visibility),
  ///   * one query per community I belong to (communityId == id,
  ///     any visibility; membership is checked by the rules).
  /// Moderators additionally get the unfiltered query (admin list
  /// rule). Each sub-query streams a live first page; older pages
  /// load by cursor via [loadMoreRequests]. Results are merged,
  /// de-duplicated, newest first, and filtered client-side as a
  /// second line of defence.
  @override
  Stream<List<RequestModel>> watchRequests() {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final existing = _controller;
    if (existing != null && !existing.isClosed && _feedUid == uid) {
      // Late listeners get the current merge immediately instead
      // of waiting for the next sub-query emission.
      return Stream.multi((listener) {
        if (_initialDone) listener.add(_lastEmitted);
        final sub = existing.stream.listen(listener.add,
            onError: listener.addError, onDone: listener.close);
        listener.onCancel = sub.cancel;
      });
    }
    _teardownFeed();
    _feedUid = uid;
    late StreamController<List<RequestModel>> controller;
    controller = StreamController<List<RequestModel>>.broadcast(
      onListen: () {
        if (_queries.isEmpty) _startFeed();
      },
      onCancel: _teardownFeed,
    );
    _controller = controller;
    return controller.stream;
  }

  void _startFeed() {
    final uid = _feedUid;
    final requests = _db.collection('requests');
    _initialPending = uid.isEmpty ? 2 : 3;
    _initialDone = false;
    _listenQuery(
        'public',
        _FeedQuery(
            requests.where('visibility', isEqualTo: 'public'), PageSizes.feed),
        initial: true);
    _listenQuery(
        'legacy',
        _FeedQuery(
            requests.where('communityId', isEqualTo: ''), PageSizes.feed),
        initial: true);
    if (uid.isEmpty) return;
    _listenQuery(
        'own',
        _FeedQuery(
            requests.where('ownerId', isEqualTo: uid), PageSizes.feedOwn),
        initial: true);
    // My communities drive the per-community queries. Member
    // communities plus owned ones (a legacy owner may not be
    // seeded in memberIds yet).
    final memberIds = <String>{};
    final ownedIds = <String>{};
    void syncMemberships() {
      final ids = {...memberIds, ...ownedIds};
      final added = ids.difference(_memberCommunityIds);
      final removed = _memberCommunityIds.difference(ids);
      _memberCommunityIds = ids;
      for (final id in removed) {
        _queries.remove('community:$id')?.sub?.cancel();
      }
      for (final id in added) {
        _listenQuery(
            'community:$id',
            _FeedQuery(
                requests.where('communityId', isEqualTo: id), PageSizes.feed));
      }
      _emit();
    }

    _auxSubs['memberships'] = _db
        .collection('communities')
        .where('memberIds', arrayContains: uid)
        .limit(100)
        .snapshots()
        .listen((snap) {
      memberIds
        ..clear()
        ..addAll(snap.docs.map((d) => d.id));
      syncMemberships();
    }, onError: (_) {});
    _auxSubs['ownedCommunities'] = _db
        .collection('communities')
        .where('ownerId', isEqualTo: uid)
        .limit(100)
        .snapshots()
        .listen((snap) {
      ownedIds
        ..clear()
        ..addAll(snap.docs.map((d) => d.id));
      syncMemberships();
    }, onError: (_) {});
    // Moderators see everything (admin list rule); checked once,
    // best effort.
    _db.collection('admins').doc(uid).get().then((doc) {
      if (doc.exists && _controller != null && !_controller!.isClosed) {
        _isAdmin = true;
        _listenQuery('adminAll', _FeedQuery(requests, PageSizes.feedAdmin));
        _emit();
      }
    }).catchError((_) {});
  }

  void _teardownFeed() {
    for (final q in _queries.values) {
      q.sub?.cancel();
    }
    _queries.clear();
    for (final sub in _auxSubs.values) {
      sub.cancel();
    }
    _auxSubs.clear();
    _memberCommunityIds = {};
    _isAdmin = false;
    _initialDone = false;
    _loadingMore = false;
  }

  @override
  void refreshRequests() {
    final controller = _controller;
    if (controller == null || controller.isClosed) return;
    _teardownFeed();
    if (controller.hasListener) _startFeed();
  }

  @override
  Future<void> loadMoreRequests() async {
    if (_loadingMore || _controller == null) return;
    final pending =
        _queries.values.where((q) => !q.exhausted && q.cursor != null).toList();
    if (pending.isEmpty) return;
    _loadingMore = true;
    try {
      await Future.wait(pending.map((q) async {
        try {
          final snap = await q._ordered
              .startAfterDocument(q.cursor!)
              .limit(q.pageSize)
              .get();
          for (final d in snap.docs) {
            final model = RequestModel.fromJson(d.data(), id: d.id);
            q.retained[model.id] = model;
          }
          if (snap.docs.isNotEmpty) q.cursor = snap.docs.last;
          if (pageExhausted(fetched: snap.docs.length, pageSize: q.pageSize)) {
            q.exhausted = true;
          }
        } catch (_) {
          // One failing sub-query (index building, offline) must
          // not block the others; it stays unexhausted for retry.
        }
      }));
      _emit();
    } finally {
      _loadingMore = false;
    }
  }

  @override
  Future<bool> sweepExpiredListing(
    RequestModel listing, {
    required String actorId,
    required String actorName,
  }) async {
    try {
      // Status only: rules allow exactly this transition for any
      // signed-in user once expiresAtTs has passed. Touching any
      // other field (even deleting legacy eventAt) would deny.
      await _db
          .collection('requests')
          .doc(listing.id)
          .update({'status': 'expired'});
    } catch (_) {
      return false;
    }
    await NotificationRepository.create().notify(
      recipientId: listing.ownerId,
      type: NotificationType.listingExpired,
      actorId: actorId,
      actorName: actorName,
      listingId: listing.id,
      listingTitle: listing.title,
      dedupeKey: expiryNoticeKey(listing),
    );
    return true;
  }

  @override
  Future<RequestModel?> getRequest(String id) async {
    if (id.isEmpty) return null;
    try {
      final doc = await _db.collection('requests').doc(id).get();
      if (!doc.exists) return null;
      return RequestModel.fromJson(doc.data() ?? {}, id: doc.id);
    } catch (_) {
      // Permission-denied (community-only, not a member) and
      // offline both read as "not available" to link routing.
      return null;
    }
  }

  /// Backfills fields on my own pre-feature listings:
  /// visibility/community (fail-closed: a legacy listing tagged
  /// with a community backfills as community-only, only untagged
  /// listings backfill as public) and expiresAtTs (the real
  /// expiry instant the sweep rules compare against; without it
  /// only the owner can sweep the listing). Best effort, once per
  /// listing per session.
  void _migrateOwnLegacy(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final batch = _db.batch();
    var writes = 0;
    for (final doc in docs) {
      final data = doc.data();
      final needsVisibility = !data.containsKey('visibility');
      final needsExpiry = !data.containsKey('expiresAtTs');
      if (!needsVisibility && !needsExpiry) continue;
      if (!_migratedIds.add(doc.id)) continue;
      final tagged = (data['communityId'] ?? '').toString().isNotEmpty;
      final expiresAt = DateTime.tryParse((data['expiresAt'] ?? '').toString());
      batch.update(doc.reference, {
        if (needsVisibility) 'visibility': tagged ? 'community' : 'public',
        if (!data.containsKey('communityId')) 'communityId': '',
        if (!data.containsKey('communityName')) 'communityName': '',
        if (needsExpiry && expiresAt != null)
          'expiresAtTs': Timestamp.fromDate(expiresAt),
      });
      writes++;
    }
    if (writes > 0) {
      batch.commit().catchError((_) {});
    }
  }

  @override
  Future<RequestModel> createRequest({
    required String ownerId,
    required String ownerName,
    required String title,
    required String description,
    required String offerCategory,
    String subcategory = '',
    String kind = 'request',
    required int validDays,
    String locationLabel = '',
    String countryCode = '',
    String city = '',
    double? latitude,
    double? longitude,
    String rewardNote = '',
    bool ownerVerified = false,
    int capacity = 1,
    bool groupActivity = false,
    DateTime? eventStartsAt,
    bool repeatWeekly = false,
    String communityId = '',
    String communityName = '',
    String? visibility,
  }) async {
    final doc = _db.collection('requests').doc();
    final now = DateTime.now();
    final request = RequestModel(
      id: doc.id,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerVerified: ownerVerified,
      title: title,
      description: description,
      offerCategory: offerCategory,
      subcategory: subcategory,
      kind: kind,
      locationLabel: locationLabel,
      countryCode: countryCode,
      city: city,
      latitude: approximateCoordinateOrNull(latitude),
      longitude: approximateCoordinateOrNull(longitude),
      rewardNote: rewardNote,
      createdAt: now,
      expiresAt: now.add(Duration(days: validDays)),
      capacity: capacity,
      groupActivity: groupActivity,
      eventStartsAt: groupActivity ? eventStartsAt : null,
      repeatWeekly: repeatWeekly,
      repeatDays: validDays,
      communityId: communityId,
      communityName: communityName,
      // Posting into a community defaults to community-only.
      visibility: resolveListingVisibility(
          visibility: visibility, communityId: communityId),
    );
    await doc.set(request.toJson()
      ..remove('id')
      ..['participants'] = [ownerId]
      // Server timestamp the client cannot forge (rules require
      // createdAtTs == request.time on create, immutable after).
      ..['createdAtTs'] = FieldValue.serverTimestamp()
      // Real expiry instant for the sweep rules (expiresAt string
      // is timezone-naive display/order only).
      ..['expiresAtTs'] = Timestamp.fromDate(request.expiresAt));
    return request;
  }

  @override
  Future<void> updateRequest(RequestModel request) async {
    // participants is managed by accept/remove flows; never let a
    // stale edit-form copy overwrite the live list.
    final data = request.toJson()
      ..remove('id')
      ..remove('participants');
    // Drop the removed event-date field from pre-removal docs so
    // strict rules (hasOnly) accept the edit.
    data['eventAt'] = FieldValue.delete();
    data['expiresAtTs'] = Timestamp.fromDate(request.expiresAt);
    data['latitude'] = approximateCoordinateOrNull(request.latitude);
    data['longitude'] = approximateCoordinateOrNull(request.longitude);
    await _db
        .collection('requests')
        .doc(request.id)
        .set(data, SetOptions(merge: true));
  }

  @override
  Future<void> deleteRequest(String id) async {
    // Tombstone first + re-emit: the card leaves every feed
    // surface immediately, even if a full live page would
    // otherwise retain the deleted doc as "pushed out".
    DeletedListings.mark(id);
    for (final q in _queries.values) {
      q.retained.remove(id);
    }
    _emit();
    // Cascade applications/chats/photo best-effort so deleting a
    // listing does not orphan them (see listing_cascade.dart).
    await deleteListingCascade(
      _db,
      id,
      deleterUid: FirebaseAuth.instance.currentUser?.uid ?? '',
      isModerator: false,
    );
  }

  @override
  Future<void> setStatus(String id, String status) async {
    await _db
        .collection('requests')
        .doc(id)
        .update({'status': status, 'eventAt': FieldValue.delete()});
  }

  @override
  Future<void> setParticipants(String id, List<String> participants) async {
    await _db
        .collection('requests')
        .doc(id)
        .update({'participants': participants, 'eventAt': FieldValue.delete()});
  }
}
