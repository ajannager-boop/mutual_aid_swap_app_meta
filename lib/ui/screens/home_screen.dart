import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/deep_link.dart';
import '../../core/expiry_sweep.dart';
import '../../core/pagination.dart';
import '../../core/install_prompt.dart';
import '../../core/saved_search.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/status.dart';
import '../../core/demo/demo_store.dart';
import '../../core/listing_discovery.dart';
import '../../core/translation_service.dart';
import '../../core/geo.dart';
import '../../core/local_notifications.dart';
import '../../core/models/application_model.dart';
import '../../core/models/community_model.dart';
import '../../core/models/reward_model.dart';
import '../../core/models/request_model.dart';
import '../../core/models/user_model.dart';
import '../../core/application_flow.dart';
import '../../core/connections_logic.dart';
import '../../core/models/message_model.dart';
import '../../core/providers.dart';
import '../../core/repositories/safety_repository.dart';
import '../../core/taxonomy.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/app_logo.dart';
import '../widgets/brand_hero.dart';
import '../widgets/category_style.dart';
import '../widgets/map_view.dart';
import '../widgets/request_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/interest_flow.dart';
import '../widgets/error_state.dart';
import '../widgets/translatable_text.dart';
import '../widgets/shimmer_card.dart';
import '../widgets/live_name.dart';
import '../widgets/tab_back_scope.dart';
import 'chat_screen.dart';
import 'communities_screen.dart';
import 'community_detail_screen.dart';
import 'group_chat_screen.dart';
import 'login_screen.dart';
import 'my_requests_screen.dart';
import 'notifications_screen.dart';
import 'public_profile_screen.dart';
import 'profile_edit_screen.dart';
import 'request_detail_screen.dart';
import 'request_form.dart';
import 'saved_searches_screen.dart';
import '../widgets/install_sheet.dart';
import 'settings_screen.dart';
import 'signup_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final List<RequestModel> _allRequests = [];
  final List<ApplicationModel> _applications = [];
  String _connFilter = ApplicationStatus.active;
  bool _connFilterTouched = false;
  final Set<String> _expandedConnGroups = {};
  StreamSubscription<List<RequestModel>>? _reqSub;
  StreamSubscription<List<ApplicationModel>>? _appSub;
  // Stream failures with nothing loaded yet surface as an
  // error state with retry instead of a misleading empty feed.
  bool _feedError = false;
  bool _appsError = false;
  late final StreamSubscription<void> _storeSub;
  late final StreamSubscription<List<AppNotification>> _notifSub;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _feedScroll = ScrollController();
  // Incremental feed reveal: render the first page of cards, then
  // grow on scroll / "show more" instead of building every card
  // (and firing every photo load) up front.
  static const _feedPageSize = PageSizes.feedReveal;
  int _visibleCount = _feedPageSize;
  int _filteredCount = 0;
  String _feedSignature = '';
  bool _loadingMoreFeed = false;
  int _autoLoadsUsed = 0;
  // Connections reveal window + cursor paging state.
  final _connScroll = ScrollController();
  int _connVisibleCount = PageSizes.connectionsReveal;
  int _connFilteredCount = 0;
  bool _loadingMoreApps = false;
  int _connAutoLoadsUsed = 0;
  String _connAutoLoadBucket = '';
  List<String> _recentSearches = [];
  bool _loading = true;
  int _tab = 0;
  String _category = 'all';
  bool _myCommunitiesOnly = false;
  Set<String> _myCommunityIds = {};
  StreamSubscription<List<CommunityModel>>? _communitySub;
  String _kindFilter = 'all'; // all | request | offer
  String _query = '';
  String _sort = 'new';
  Timer? _debounce;
  int? _radiusKm;
  bool _verifyBannerDismissed = false;
  bool _verifyBusy = false;
  UserModel _profile = UserModel(uid: '', name: '');
  final Set<String> _expiryNotified = {};
  // Listings/applications this session already sweep-attempted, so
  // a denied transition (legacy listing without expiresAtTs) is
  // not retried on every feed emission.
  final Set<String> _sweepTried = {};
  final Set<String> _applicantEndTried = {};
  int _unread = 0;
  Set<String> _favorites = {};
  Map<String, DateTime> _readState = {};
  final Map<String, List<MessageModel>> _threadMessages = {};
  final Map<String, StreamSubscription<List<MessageModel>>> _threadSubs = {};
  StreamSubscription<Set<String>>? _favSub;
  StreamSubscription<User?>? _authSub;
  bool _sessionEnded = false;
  StreamSubscription<Map<String, DateTime>>? _readSub;
  final Map<String, String> _nameCache = {};
  // Tabs build lazily on first visit, then stay alive in an
  // IndexedStack (scroll state preserved, map tiles not refetched
  // on every tab switch).
  final Set<int> _visitedTabs = {0};
  // Profile ratings stream, created once in initState.
  late final Stream<List<RewardModel>> _ratingsStream;
  // Filtered-feed cache: _filteredRequests() is called several
  // times per build (header count, feed, map) and sorts with a
  // match-score lookup; recompute only when inputs change.
  bool _savedSearchesChecked = false;
  bool _profileLoaded = false;
  List<RequestModel>? _filteredCache;
  String _filteredCacheKey = '';
  int _requestsVersion = 0;

  String get _uid {
    if (DemoStore.instance.demoMode) return DemoStore.demoUid;
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  void _subscribeRequests() {
    _reqSub?.cancel();
    _reqSub =
        ref.read(requestRepositoryProvider).watchRequests().listen((list) {
      if (!mounted) return;
      setState(() {
        _allRequests
          ..clear()
          ..addAll(list);
        _requestsVersion++;
        _loading = false;
        _feedError = false;
      });
      _syncThreads();
      _consumeDeepLink(list);
      _checkSavedSearches(list);
      _handleExpiredListings(list);
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          LocalNotifications.sync(
            requests: list,
            uid: _uid,
            expiryTitle: l10n.notifListingExpiredTitle,
            expiryBody: l10n.notifListingExpiredBody,
          );
        }
      }
    }, onError: (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _feedError = true;
        });
      }
    });
  }

  void _subscribeApplications() {
    _appSub?.cancel();
    _appSub = ref
        .read(applicationRepositoryProvider)
        .watchApplications(_uid)
        .listen((list) {
      if (!mounted) return;
      setState(() {
        _applications
          ..clear()
          ..addAll(list);
        _appsError = false;
      });
      _syncThreads();
      _endOwnExpiredInterest();
    }, onError: (_) {
      // Signing out revokes Firestore access while listeners are
      // closing; that expected permission error is not user-facing,
      // hence the uid guard.
      if (mounted && _uid.isNotEmpty) setState(() => _appsError = true);
    });
  }

  /// Opens the listing from a share deep link (?listing=<id>) once
  /// the feed has loaded. Unknown ids are ignored once a non-empty
  /// feed proves the listing is not there; an empty first emission
  /// (still loading) keeps the link pending for the next one.
  void _consumeDeepLink(List<RequestModel> list) {
    // Community invite link (?community=<id>&code=<code>): open
    // the community once; the screen auto-joins with a valid code.
    final communityId = DeepLink.pendingCommunityId;
    if (communityId != null) {
      final code = DeepLink.pendingCommunityCode;
      DeepLink.pendingCommunityId = null;
      DeepLink.pendingCommunityCode = '';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => CommunityDetailScreen(
                communityId: communityId, inviteCode: code),
          ));
        }
      });
    }
    final id = DeepLink.pendingListingId;
    if (id == null) return;
    RequestModel? match;
    for (final r in list) {
      if (r.id == id) match = r;
    }
    if (match == null) {
      // Not in the (partial, capped) feed yet: fetch the single
      // document before declaring the link dead -- a community
      // or own listing can arrive in a later sub-query, and an
      // old listing may sit beyond the feed cap entirely.
      DeepLink.pendingListingId = null;
      ref.read(requestRepositoryProvider).getRequest(id).then((fetched) {
        if (!mounted) return;
        if (fetched == null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:
                  Text(AppLocalizations.of(context)!.listingLinkUnavailable)));
        } else if (fetched.ownerId != _uid &&
            DemoStore.instance.isBlocked(fetched.ownerId)) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(AppLocalizations.of(context)!.listingLinkBlocked)));
        } else {
          _openDetail(fetched);
        }
      });
      return;
    }
    DeepLink.pendingListingId = null;
    if (match.ownerId != _uid && DemoStore.instance.isBlocked(match.ownerId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(AppLocalizations.of(context)!.listingLinkBlocked)));
      });
      return;
    }
    final request = match;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openDetail(request);
    });
  }

  void _onFeedScroll() {
    if (!_feedScroll.hasClients) return;
    final pos = _feedScroll.position;
    if (pos.pixels < pos.maxScrollExtent - 600) return;
    if (_visibleCount < _filteredCount) {
      setState(() => _visibleCount += _feedPageSize);
    } else {
      _loadMoreFeed();
    }
  }

  Future<void> _loadMoreFeed() async {
    final repo = ref.read(requestRepositoryProvider);
    if (_loadingMoreFeed || !repo.hasMoreRequests) return;
    setState(() => _loadingMoreFeed = true);
    try {
      await repo.loadMoreRequests();
      if (mounted) setState(() => _visibleCount += _feedPageSize);
    } finally {
      if (mounted) setState(() => _loadingMoreFeed = false);
    }
  }

  void _onConnScroll() {
    if (!_connScroll.hasClients) return;
    final pos = _connScroll.position;
    if (pos.pixels < pos.maxScrollExtent - 600) return;
    if (_connVisibleCount < _connFilteredCount) {
      setState(() => _connVisibleCount += PageSizes.connectionsReveal);
    } else {
      _loadMoreApps();
    }
  }

  Future<void> _loadMoreApps() async {
    final repo = ref.read(applicationRepositoryProvider);
    if (_loadingMoreApps || !repo.hasMoreApplications) return;
    setState(() => _loadingMoreApps = true);
    try {
      await repo.loadMoreApplications(_uid);
      if (mounted) {
        setState(() => _connVisibleCount += PageSizes.connectionsReveal);
      }
    } finally {
      if (mounted) setState(() => _loadingMoreApps = false);
    }
  }

  void _retryFeed() {
    setState(() {
      _feedError = false;
      _loading = _allRequests.isEmpty;
    });
    if (_reqSub != null) {
      // Shared feed stream: restart its queries from page one
      // instead of resubscribing (other screens share it too).
      ref.read(requestRepositoryProvider).refreshRequests();
    } else {
      _subscribeRequests();
    }
  }

  void _retryApplications() {
    setState(() => _appsError = false);
    if (_appSub != null) {
      ref.read(applicationRepositoryProvider).refreshApplications();
    } else {
      _subscribeApplications();
    }
  }

  @override
  void initState() {
    super.initState();
    _feedScroll.addListener(_onFeedScroll);
    _connScroll.addListener(_onConnScroll);
    _loadRecentSearches();
    _searchFocus.addListener(() {
      if (!mounted) return;
      // Leaving the field commits the typed query as a recent
      // search (typing alone would record partial queries).
      if (!_searchFocus.hasFocus) {
        _commitRecentSearch(_searchController.text);
      }
      setState(() {});
    });
    _ratingsStream = ref.read(ratingRepositoryProvider).watchRatingsFor(_uid);
    _subscribeRequests();
    _subscribeApplications();
    _communitySub =
        ref.read(communityRepositoryProvider).watchCommunities().listen((list) {
      if (!mounted) return;
      final mine = list.where((c) => c.isMember(_uid)).map((c) => c.id).toSet();
      if (mine.length != _myCommunityIds.length ||
          !mine.containsAll(_myCommunityIds)) {
        setState(() => _myCommunityIds = mine);
      }
    }, onError: (_) {});
    _notifSub = ref
        .read(notificationRepositoryProvider)
        .watchNotifications(_uid)
        .listen((list) {
      if (!mounted) return;
      setState(() => _unread = list.where((n) => !n.read).length);
    }, onError: (_) {});
    if (DemoStore.instance.demoMode) {
      _profile = DemoStore.instance.demoUser();
    }
    _storeSub = DemoStore.instance.changes.listen((_) {
      if (!mounted) return;
      setState(() {
        if (DemoStore.instance.demoMode) {
          _profile = DemoStore.instance.demoUser();
        }
      });
    });
    final personal = ref.read(personalRepositoryProvider);
    _favSub = personal.watchFavorites(_uid).listen((fav) {
      if (mounted) setState(() => _favorites = fav);
    }, onError: (_) {});
    _readSub = personal.watchReadState(_uid).listen((state) {
      if (mounted) setState(() => _readState = state);
    }, onError: (_) {});
    _loadProfile();
    // Revoked/expired session (password changed elsewhere, account
    // disabled, token revoked): leave Home for the login screen
    // instead of sitting on stale data with failing streams.
    // Demo mode has no Firebase session and is exempt.
    if (!DemoStore.instance.demoMode) {
      try {
        _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
          if (user == null && mounted && !_sessionEnded) {
            _sessionEnded = true;
            final l10n = AppLocalizations.of(context);
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
            if (l10n != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.sessionExpired)));
            }
          }
        }, onError: (_) {});
      } catch (_) {}
    }
  }

  /// Chat threads the user can see: 1:1 per application in a chat
  /// status, group thread per group listing (deduped across the
  /// user's applications on it). Bounded: one listener per thread,
  /// messages capped at kPreviewMessageLimit; preview/unread derive
  /// from the same stream the chat screen uses.
  String? _threadKeyFor(ApplicationModel app) {
    // Waitlisted after chatting keeps the (read-only) history
    // reachable; writing stays gated by status in ChatScreen.
    if (![
      ApplicationStatus.chatting,
      ApplicationStatus.active,
      'completed',
      ApplicationStatus.waitlisted
    ].contains(app.status)) {
      return null;
    }
    // Archive deleted from my own view: no preview/unread either.
    if (app.status == 'completed' &&
        app.chatReopenState != ChatReopenState.open &&
        app.archiveHiddenFor.contains(_uid)) {
      return null;
    }
    final req = _requestById(app.requestId);
    if (req != null &&
        req.isGroup &&
        app.status != ApplicationStatus.chatting &&
        app.status != ApplicationStatus.waitlisted) {
      return groupThreadKey(req.id);
    }
    return appThreadKey(app.id);
  }

  void _syncThreads() {
    final wanted = <String, bool>{}; // key -> isGroup
    for (final app in _applications) {
      final key = _threadKeyFor(app);
      if (key != null) wanted[key] = key.startsWith('group_');
    }
    for (final key in _threadSubs.keys.toList()) {
      if (!wanted.containsKey(key)) {
        _threadSubs.remove(key)?.cancel();
        _threadMessages.remove(key);
      }
    }
    final repo = ref.read(messageRepositoryProvider);
    wanted.forEach((key, isGroup) {
      if (_threadSubs.containsKey(key)) return;
      final stream = isGroup
          ? repo.watchGroupMessages(key.substring(6),
              limit: kPreviewMessageLimit)
          : repo.watchMessages(key, limit: kPreviewMessageLimit);
      _threadSubs[key] = stream.listen((msgs) {
        if (!mounted) return;
        // Skip the whole-home rebuild when nothing visible
        // changed (same last message + count): thread streams
        // re-emit on unrelated writes.
        final previous = _threadMessages[key];
        if (previous != null &&
            previous.length == msgs.length &&
            (msgs.isEmpty || previous.last.id == msgs.last.id)) {
          _threadMessages[key] = msgs;
          return;
        }
        setState(() => _threadMessages[key] = msgs);
      }, onError: (_) {});
    });
  }

  int _threadUnread(String? key) {
    if (key == null) return 0;
    return unreadCount(_threadMessages[key] ?? const [], _uid, _readState[key]);
  }

  int get _totalUnread =>
      _threadMessages.keys.fold(0, (sum, k) => sum + _threadUnread(k));

  /// No server scheduler on the free plan, so expiry is handled
  /// client-side by whoever encounters the listing (feed,
  /// community page, saved-search check): any signed-in user
  /// flips an expired open listing to `expired` — rules allow
  /// exactly that transition once the expiry instant passed —
  /// and the owner is notified once (deterministic dedupe id
  /// shared by owner and sweeper). A listing nobody views stays
  /// open in storage but hidden by the date filter everywhere.
  void _handleExpiredListings(List<RequestModel> list) {
    final now = DateTime.now();
    for (final r in list) {
      // Weekly-recurring offers/groups republish themselves
      // instead of expiring; applicants stay attached. Only the
      // owner republishes, so others never sweep these.
      if (shouldAutoRepublish(r, _uid, now)) {
        final key = 'repub_${r.id}_${r.expiresAt.millisecondsSinceEpoch}';
        if (!_expiryNotified.add(key)) continue;
        ref.read(requestRepositoryProvider).updateRequest(r.copyWith(
              expiresAt: republishedExpiry(r, now),
            ));
        ref.read(notificationRepositoryProvider).notify(
              recipientId: _uid,
              type: NotificationType.listingRepublished,
              actorId: _uid,
              listingId: r.id,
              listingTitle: r.title,
              dedupeKey: key,
            );
      }
    }
    for (final r in sweepCandidates(list, now, alreadyTried: _sweepTried)) {
      _sweepTried.add(r.id);
      _sweepOne(r);
    }
    _endOwnExpiredInterest();
  }

  Future<void> _sweepOne(RequestModel r) async {
    final done = await ref
        .read(requestRepositoryProvider)
        .sweepExpiredListing(r, actorId: _uid, actorName: _profile.name);
    if (!done || r.ownerId != _uid) return;
    // Applicants on my expired listing must not be left hanging:
    // end open interest and tell them once (deduped; the same id
    // the applicant's own next-open flow uses).
    for (final app in _applications
        .where((a) => a.requestId == r.id && endsOnListingClose(a.status))) {
      ref
          .read(applicationRepositoryProvider)
          .setStatus(app.id, ApplicationStatus.notSelected);
      ref.read(notificationRepositoryProvider).notify(
            recipientId: app.applicantId,
            type: NotificationType.listingClosed,
            actorId: _uid,
            actorName: r.ownerName,
            listingId: r.id,
            listingTitle: r.title,
            applicationId: app.id,
            dedupeKey: expiryClosedNoticeKey(app.id, r),
          );
    }
  }

  /// My own open interest on a listing that expired (whoever
  /// swept it) or closed without the owner ending it: end it and
  /// notify myself once. A third-party sweeper cannot enumerate
  /// or touch other people's applications — that would leak
  /// applicant ids/intros — so applicants close their own here;
  /// rules allow exactly that transition.
  void _endOwnExpiredInterest() {
    if (_uid.isEmpty) return;
    for (final app in _applications) {
      if (app.applicantId != _uid || !endsOnListingClose(app.status)) {
        continue;
      }
      final listing = _requestById(app.requestId);
      if (listing == null) continue;
      final ended = listing.status == 'expired' ||
          listing.status == 'closed' ||
          (listing.isOpen && listing.isExpired && !listing.repeatWeekly);
      if (!ended || !_applicantEndTried.add(app.id)) continue;
      ref
          .read(applicationRepositoryProvider)
          .setStatus(app.id, ApplicationStatus.notSelected);
      ref.read(notificationRepositoryProvider).notify(
            recipientId: _uid,
            type: NotificationType.listingClosed,
            actorId: _uid,
            actorName: listing.ownerName,
            listingId: listing.id,
            listingTitle: listing.title,
            applicationId: app.id,
            dedupeKey: expiryClosedNoticeKey(app.id, listing),
          );
    }
  }

  Future<void> _loadProfile() async {
    SafetyRepository().loadBlocks(_uid);
    try {
      final user = await ref.read(userRepositoryProvider).getUser(_uid);
      if (user != null && mounted) setState(() => _profile = user);
    } catch (_) {}
    _profileLoaded = true;
    if (_allRequests.isNotEmpty) _checkSavedSearches(_allRequests);
  }

  /// Saved-search alerts, checked once per app open (no push
  /// sender on Spark): new listings matching a saved search land
  /// in the in-app inbox with a deterministic dedupe id, then the
  /// search's lastCheckedAt advances so nothing alerts twice.
  Future<void> _checkSavedSearches(List<RequestModel> list) async {
    // Encountering expired listings here sweeps them too (the
    // session tried-set makes repeat calls no-ops).
    _handleExpiredListings(list);
    if (_savedSearchesChecked || _uid.isEmpty) return;
    if (!DemoStore.instance.demoMode && !_profileLoaded) return;
    _savedSearchesChecked = true;
    try {
      final personal = ref.read(personalRepositoryProvider);
      final searches = await personal.watchSavedSearches(_uid).first;
      final now = DateTime.now();
      for (final search in searches) {
        final matches = savedSearchNewMatches(
          search,
          list,
          uid: _uid,
          distanceKm: _distanceKm,
        );
        for (final r in matches) {
          await ref.read(notificationRepositoryProvider).notify(
                recipientId: _uid,
                type: NotificationType.savedSearchMatch,
                actorId: _uid,
                listingId: r.id,
                listingTitle: r.title,
                dedupeKey: 'ss_${search.id}_${r.id}',
              );
        }
        await personal.saveSavedSearch(
            _uid,
            search.copyWith(
                lastCheckedAt: savedSearchWatermark(
              alerted: matches,
              cap: 5,
              now: now,
              previous: search.lastCheckedAt,
            )));
      }
    } catch (_) {
      // Alerts are best-effort; a failed check retries next open
      // because lastCheckedAt only advances on success per search.
      _savedSearchesChecked = false;
    }
  }

  Future<void> _saveCurrentSearch() async {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final search = SavedSearch(
      id: 'ss${now.microsecondsSinceEpoch}',
      query: _searchController.text.trim(),
      category: _category,
      kind: _kindFilter == 'favorites' ? 'all' : _kindFilter,
      radiusKm: _radiusKm,
      createdAt: now,
      // Only listings from now on alert; the current feed is
      // already visible to the user.
      lastCheckedAt: now,
    );
    await ref.read(personalRepositoryProvider).saveSavedSearch(_uid, search);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.savedSearchSaved)));
  }

  Future<void> _openSavedSearches() async {
    final picked = await Navigator.of(context).push<SavedSearch>(
      MaterialPageRoute(builder: (_) => const SavedSearchesScreen()),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _query = picked.query.trim().toLowerCase();
      _searchController.text = picked.query;
      _category = picked.category;
      _kindFilter = picked.kind;
      _radiusKm = picked.radiusKm;
    });
  }

  static const _recentSearchesKey = 'recent_searches_v1';

  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_recentSearchesKey) ?? const [];
      if (mounted) {
        setState(() => _recentSearches = normalizeRecentSearches(stored));
      }
    } catch (_) {}
  }

  Future<void> _persistRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_recentSearchesKey, _recentSearches);
    } catch (_) {}
  }

  void _commitRecentSearch(String raw) {
    final next = addRecentSearch(_recentSearches, raw);
    if (next.length == _recentSearches.length &&
        next.every(_recentSearches.contains)) {
      // Still refresh order when an existing entry moved to front.
      if (next.isEmpty || next.first == _recentSearches.first) return;
    }
    setState(() => _recentSearches = next);
    _persistRecentSearches();
  }

  void _applyRecentSearch(String query) {
    _debounce?.cancel();
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    setState(() => _query = query.trim().toLowerCase());
    _commitRecentSearch(query);
    _searchFocus.unfocus();
  }

  void _removeRecentSearch(String query) {
    setState(() =>
        _recentSearches = _recentSearches.where((e) => e != query).toList());
    _persistRecentSearches();
  }

  void _clearRecentSearches() {
    setState(() => _recentSearches = []);
    _persistRecentSearches();
  }

  bool get _filtersActive =>
      _query.isNotEmpty ||
      _kindFilter != 'all' ||
      _category != 'all' ||
      _radiusKm != null ||
      _myCommunitiesOnly ||
      _sort != 'new';

  void _clearAllFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _kindFilter = 'all';
      _category = 'all';
      _radiusKm = null;
      _myCommunitiesOnly = false;
      _sort = 'new';
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _reqSub?.cancel();
    _appSub?.cancel();
    _communitySub?.cancel();
    _storeSub.cancel();
    _notifSub.cancel();
    _favSub?.cancel();
    _authSub?.cancel();
    _readSub?.cancel();
    for (final s in _threadSubs.values) {
      s.cancel();
    }
    _searchController.dispose();
    _searchFocus.dispose();
    _feedScroll.dispose();
    _connScroll.dispose();
    super.dispose();
  }

  List<RequestModel> get _openRequests =>
      _allRequests.where((r) => r.isOpen && !r.isExpired).toList();

  List<ApplicationModel> get _myApplications =>
      _applications.where((a) => a.applicantId == _uid).toList();

  ApplicationModel? _myApplicationFor(String requestId) {
    for (final a in _applications) {
      if (a.requestId == requestId && a.applicantId == _uid) return a;
    }
    return null;
  }

  String? _myStatusFor(String requestId) =>
      _myApplicationFor(requestId)?.status;

  RequestModel? _requestById(String id) {
    for (final r in _allRequests) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<RequestModel> _filteredRequests() {
    final locale = Localizations.localeOf(context).languageCode;
    final cacheKey = '$_requestsVersion|$_kindFilter|$_category|$_query|'
        '$_radiusKm|$_sort|$locale|${_favorites.length}|'
        '${DemoStore.instance.blockedUsers.length}|'
        '${_profile.skills.join(',')}|${_profile.latitude}|'
        '${_profile.longitude}|$_uid|$_myCommunitiesOnly|'
        '${_myCommunityIds.length}';
    final cached = _filteredCache;
    if (cached != null && _filteredCacheKey == cacheKey) return cached;
    final list = _openRequests.where((r) {
      if (r.ownerId != _uid && DemoStore.instance.isBlocked(r.ownerId)) {
        return false;
      }
      final matchesKind = _kindFilter == 'all' ||
          r.kind == _kindFilter ||
          (_kindFilter == 'favorites' && _favorites.contains(r.id));
      final matchesCategory =
          _category == 'all' || r.offerCategory == _category;
      final matchesQuery = listingMatchesQuery(
        r,
        _query,
        translatedTitle: TranslationService.cachedTranslation(r.title, locale),
        translatedDescription:
            TranslationService.cachedTranslation(r.description, locale),
        categoryLabel: localizedCategory(context, r.offerCategory),
        skillLabel:
            r.subcategory.isEmpty ? '' : localizedSkill(context, r.subcategory),
      );
      final dist = _distanceKm(r);
      // Without a profile location a radius cannot be applied;
      // show everything (with a prompt to set the city) instead of
      // filtering the whole feed out.
      final matchesRadius = _radiusKm == null ||
          !_hasProfileLocation ||
          (dist != null && dist <= _radiusKm!);
      final matchesCommunity =
          !_myCommunitiesOnly || _myCommunityIds.contains(r.communityId);
      return matchesKind &&
          matchesCategory &&
          matchesQuery &&
          matchesRadius &&
          matchesCommunity;
    }).toList();
    // Precompute match scores once (was O(n^2 log n): the sort
    // comparator rescanned all requests per comparison).
    final ownRequestCategories = {
      for (final o in _openRequests)
        if (o.ownerId == _uid && !o.isOffer) o.offerCategory,
    };
    int matchScore(RequestModel r) {
      if (r.ownerId == _uid) return 0;
      if (!r.isOffer && skillsCoverCategory(_profile.skills, r.offerCategory)) {
        return 1;
      }
      if (r.isOffer && ownRequestCategories.contains(r.offerCategory)) {
        return 1;
      }
      return 0;
    }

    final scores = {for (final r in list) r.id: matchScore(r)};
    list.sort((a, b) => compareListings(
          a,
          b,
          _sort,
          distanceKm: _distanceKm,
          matchScore: (r) => scores[r.id] ?? 0,
        ));
    _filteredCache = list;
    _filteredCacheKey = cacheKey;
    return list;
  }

  bool get _hasProfileLocation =>
      _profile.latitude != null && _profile.longitude != null;

  double? _distanceKm(RequestModel r) {
    final plat = _profile.latitude;
    final plng = _profile.longitude;
    final rlat = r.latitude;
    final rlng = r.longitude;
    if (plat == null || plng == null || rlat == null || rlng == null) {
      return null;
    }
    return haversineKm(plat, plng, rlat, rlng);
  }

  String? _matchLabel(RequestModel r) {
    if (r.ownerId == _uid) return null;
    final l10n = AppLocalizations.of(context)!;
    if (!r.isOffer && skillsCoverCategory(_profile.skills, r.offerCategory)) {
      return l10n.matchesYourSkills;
    }
    if (r.isOffer &&
        _openRequests.any((o) =>
            o.ownerId == _uid &&
            !o.isOffer &&
            o.offerCategory == r.offerCategory)) {
      return l10n.matchesYourRequest;
    }
    return null;
  }

  Future<void> _interest(RequestModel request) => showInterestFlow(
        context,
        ref,
        request,
        uid: _uid,
        actorName: _profile.name.isNotEmpty
            ? _profile.name
            : (currentFirebaseUser()?.displayName ?? ''),
      );

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(
          onOpenListing: (id) {
            final request = _requestById(id);
            if (request != null) _openDetail(request);
          },
          onOpenConnections: (bucket) => setState(() {
            _tab = 3;
            _visitedTabs.add(3);
            _connFilter = bucket;
            _connFilterTouched = true;
            _connVisibleCount = PageSizes.connectionsReveal;
            _connAutoLoadsUsed = 0;
          }),
        ),
      ),
    );
  }

  Future<void> _showAddDialog() async {
    await showDialog<bool>(
      context: context,
      builder: (_) => const RequestFormDialog(),
    );
  }

  Future<void> _openDetail(RequestModel r) async {
    // Detail pops with the listing the user wants to help with,
    // which may be a "similar listing" rather than [r] itself.
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RequestDetailScreen(request: r)),
    );
  }

  /// Connections listing title tap -> listing detail. A deleted
  /// (or no longer visible) listing degrades to a kind message
  /// instead of a dead tap; blocked owners stay hidden.
  void _openConnectionListing(RequestModel? req) {
    final l10n = AppLocalizations.of(context)!;
    if (req == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.requestNoLongerAvailable)));
      return;
    }
    if (req.ownerId != _uid && DemoStore.instance.isBlocked(req.ownerId)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.listingLinkBlocked)));
      return;
    }
    _openDetail(req);
  }

  void _openChat(ApplicationModel app) {
    final req = _requestById(app.requestId);
    if (req == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppLocalizations.of(context)!.requestNoLongerAvailable)),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(request: req, application: app),
      ),
    );
  }

  Future<void> _logout() async {
    _sessionEnded = true; // intentional sign-out, not a revoked session
    final store = DemoStore.instance;
    final authRepo = store.demoMode ? null : ref.read(authRepositoryProvider);
    if (store.demoMode) {
      store.setDemoMode(false);
      ref.read(demoModeProvider.notifier).state = false;
    }
    if (!mounted) return;
    // Leave Home first so its Firestore listeners are disposed before
    // auth is revoked; otherwise sign-out surfaces permission-denied
    // stream errors from queries that were valid a moment earlier.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
    try {
      await authRepo?.logout();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = AppColors.isDark(context);
    return TabBackScope(
      tab: _tab,
      onSelectTab: (i) => setState(() {
        _tab = i;
        _visitedTabs.add(i);
      }),
      child: Scaffold(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.background,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1100;
            final stack = IndexedStack(
              index: _tab,
              children: [
                if (_visitedTabs.contains(0))
                  _buildHome()
                else
                  const SizedBox.shrink(),
                if (_visitedTabs.contains(1))
                  _buildEvents()
                else
                  const SizedBox.shrink(),
                if (_visitedTabs.contains(2))
                  _buildMap()
                else
                  const SizedBox.shrink(),
                if (_visitedTabs.contains(3))
                  _buildConnections()
                else
                  const SizedBox.shrink(),
                if (_visitedTabs.contains(4))
                  _buildProfile()
                else
                  const SizedBox.shrink(),
              ],
            );
            if (!wide) return stack;
            return Row(
              children: [
                _desktopRail(l10n),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: stack,
                    ),
                  ),
                ),
                if (_tab == 0) ...[
                  const VerticalDivider(width: 1),
                  SizedBox(width: 300, child: _rightRail(l10n)),
                ],
              ],
            );
          }),
        ),
        bottomNavigationBar: MediaQuery.sizeOf(context).width >= 1100
            ? null
            : NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() {
                  _tab = i;
                  _visitedTabs.add(i);
                }),
                backgroundColor: AppColors.surfaceOf(context),
                indicatorColor: AppColors.primaryOf(context).withOpacity(0.20),
                destinations: [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: l10n.navHome,
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.event_outlined),
                    selectedIcon: Icon(Icons.event_rounded),
                    label: l10n.navEvents,
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.map_outlined),
                    selectedIcon: Icon(Icons.map_rounded),
                    label: l10n.navMap,
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: _totalUnread > 0,
                      label: Text('$_totalUnread'),
                      child: const Icon(Icons.handshake_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: _totalUnread > 0,
                      label: Text('$_totalUnread'),
                      child: const Icon(Icons.handshake_rounded),
                    ),
                    label: l10n.navConnections,
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: l10n.navProfile,
                  ),
                ],
              ),
        // Wide layout already has the orange CTA in the left
        // rail; the scaffold FAB duplicated it over the right rail.
        floatingActionButton:
            _tab == 0 && MediaQuery.sizeOf(context).width < 1100
                ? FloatingActionButton.extended(
                    elevation: 2,
                    highlightElevation: 2,
                    onPressed: _showAddDialog,
                    backgroundColor: AppColors.accentText,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.addRequest),
                  )
                : null,
      ),
    );
  }

  Widget _buildHome() {
    final filtered = _filteredRequests();
    _filteredCount = filtered.length;
    // Any filter/sort change restarts the incremental reveal from
    // the first page (field reset only; no setState in build).
    final signature =
        '$_kindFilter|$_category|$_query|$_radiusKm|$_sort|$_myCommunitiesOnly';
    if (signature != _feedSignature) {
      _feedSignature = signature;
      _visibleCount = _feedPageSize;
      _autoLoadsUsed = 0;
    }
    // Active filter/search/sort with too few loaded results:
    // fetch older cursor pages (bounded) so an older match is
    // found instead of the feed looking empty. Manual show-more
    // continues past the bound.
    if (shouldAutoLoadMore(
      filtersActive: _filtersActive,
      resultCount: filtered.length,
      revealWindow: _feedPageSize,
      hasMore: ref.read(requestRepositoryProvider).hasMoreRequests,
      loadingMore: _loadingMoreFeed,
      autoLoadsUsed: _autoLoadsUsed,
    )) {
      _autoLoadsUsed++;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadMoreFeed());
    }
    final visibleCount =
        _visibleCount < filtered.length ? _visibleCount : filtered.length;
    return RefreshIndicator(
      onRefresh: () async {
        // Real refresh: re-subscribe the feed + applications
        // streams (fresh server read) and reload the profile,
        // instead of only repainting local state.
        _retryFeed();
        _retryApplications();
        if (DemoStore.instance.demoMode) {
          setState(() => _profile = DemoStore.instance.demoUser());
        } else {
          await _loadProfile();
        }
        await Future<void>.delayed(const Duration(milliseconds: 600));
      },
      color: AppColors.primary,
      child: CustomScrollView(
        controller: _feedScroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Collapsing hero: full banner at the top, shrinks to a
          // compact logo + bell + avatar bar while browsing.
          SliverAppBar(
            pinned: true,
            // Grow with the system font scale: at 1.3 the fixed
            // 204 hero overflowed by 20px (stats row clipped).
            expandedHeight:
                _heroExpandedHeight(MediaQuery.sizeOf(context).width),
            toolbarHeight: 64,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: _buildHeader(),
          ),
          // Search + kind filter stay pinned under the compact bar.
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickySearchDelegate(
              extent: 136 +
                  ((MediaQuery.textScalerOf(context).scale(1) - 1) * 44)
                      .clamp(0.0, 26.0)
                      .ceilToDouble(),
              background: AppColors.isDark(context)
                  ? AppColors.darkBackground
                  : AppColors.background,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSearchField(),
                    const SizedBox(height: 8),
                    _buildKindFilter(),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
            sliver: SliverList.list(
              children: [
                _buildVerifyBanner(),
                _buildDemoBanner(),
                _buildInstallHint(),
                _buildRecentSearches(),
                const SizedBox(height: 12),
                _buildCategoryChips(),
                const SizedBox(height: 10),
                _buildNearbyToggle(),
                const SizedBox(height: 8),
                _buildCommunitiesRow(),
                if (MediaQuery.sizeOf(context).width < 1100) ...[
                  const SizedBox(height: 12),
                  _digestCard(AppLocalizations.of(context)!),
                ],
                if (_filtersActive) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _clearAllFilters,
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
                      label:
                          Text(AppLocalizations.of(context)!.clearAllFilters),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        textStyle: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                _buildSectionTitle(filtered.length),
                const SizedBox(height: 6),
                if (_loading)
                  ...List.generate(3, (_) => const ShimmerCard())
                else if (_feedError && _allRequests.isEmpty)
                  ErrorState(onRetry: _retryFeed)
                else if (filtered.isEmpty)
                  _buildEmptyState()
                else ...[
                  ...List.generate(
                    visibleCount,
                    (i) => _animatedCard(i, filtered[i]),
                  ),
                  if (visibleCount < filtered.length ||
                      ref.read(requestRepositoryProvider).hasMoreRequests)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: OutlinedButton(
                        onPressed: _loadingMoreFeed
                            ? null
                            : () {
                                if (visibleCount < filtered.length) {
                                  setState(
                                      () => _visibleCount += _feedPageSize);
                                } else {
                                  _loadMoreFeed();
                                }
                              },
                        child: _loadingMoreFeed
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(AppLocalizations.of(context)!.feedShowMore(
                                visibleCount < filtered.length
                                    ? (filtered.length - visibleCount >
                                            _feedPageSize
                                        ? _feedPageSize
                                        : filtered.length - visibleCount)
                                    : _feedPageSize)),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bellButton(double size) {
    return Semantics(
      button: true,
      label: _unread > 0
          ? '${AppLocalizations.of(context)!.notifications} ($_unread)'
          : AppLocalizations.of(context)!.notifications,
      child: GestureDetector(
        onTap: _openNotifications,
        // 48dp hit area; the visual box stays [size].
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    // Opaque surface: the old translucent-white bell
                    // (pine-hero remnant) vanished on the cream /
                    // illustration hero.
                    color: AppColors.surfaceOf(context).withOpacity(0.94),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Icon(Icons.notifications_rounded,
                      color: AppColors.primaryOf(context)),
                ),
                if (_unread > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: AppColors.badgeRed,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$_unread',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarButton(double size) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.navProfile,
      child: GestureDetector(
        onTap: () => setState(() {
          _tab = 4;
          _visitedTabs.add(4);
        }),
        // 48dp hit area; the visual box stays [size]. Gradient
        // darkened so the white initial keeps AA contrast
        // (white on the decorative orange was 2.9:1).
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [
                  AppColors.accentText,
                  AppColors.accentDeep,
                ]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _profile.name.isNotEmpty ? _profile.name.substring(0, 1) : 'E',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Collapsing hero (SliverAppBar flexibleSpace): full banner at
  /// the top of the feed; as the user scrolls it shrinks smoothly
  /// to a compact bar with logo + bell + avatar. Greeting and the
  /// stats chips exist only in the expanded state.
  /// Expanded hero height. The SliverAppBar and the header's
  /// collapse math must agree, or the greeting sits faded and
  /// the stat pills clip at rest. Narrow screens wrap the pills
  /// onto a second row; large text scale grows every line.
  double _heroExpandedHeight(double width) =>
      268.0 +
      (width < 400 ? 40.0 : 0.0) +
      ((MediaQuery.textScalerOf(context).scale(1) - 1) * 170).clamp(0.0, 70.0);

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final expanded = _heroExpandedHeight(constraints.maxWidth);
        const collapsed = 64.0;
        final t = ((expanded - constraints.maxHeight) / (expanded - collapsed))
            .clamp(0.0, 1.0);
        final heroOpacity = (1 - t * 1.6).clamp(0.0, 1.0);
        return ClipRRect(
          borderRadius:
              BorderRadius.vertical(bottom: Radius.circular(28 - 12 * t)),
          child: Container(
            width: double.infinity,
            color: AppColors.isDark(context)
                ? AppColors.darkBackground
                : AppColors.background,
            child: Stack(
              children: [
                // Painterly illustration bleeding in from the right,
                // fading into the cream (direction D hero).
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  // Cap by the header's own width, not the screen:
                  // on desktop the centre column is ~760 wide, so a
                  // screen-relative width covered the whole header
                  // and the greeting sat on the illustration.
                  width: (constraints.maxWidth * 0.46).clamp(0.0, 420.0),
                  child: Opacity(
                    opacity: heroOpacity,
                    child: ShaderMask(
                      shaderCallback: (rect) => const LinearGradient(
                        colors: [Colors.transparent, Colors.white],
                        stops: [0.0, 0.7],
                      ).createShader(rect),
                      blendMode: BlendMode.dstIn,
                      child: Image.asset(
                        brandIllustrationAsset,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.55, 0),
                      ),
                    ),
                  ),
                ),
                // Fixed expanded height, clipped while collapsing
                // (no overflow as the bar shrinks).
                OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: expanded,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const BrandMark(size: 34),
                            const SizedBox(width: 9),
                            Text(
                              'Elver',
                              style: TextStyle(
                                color: AppColors.isDark(context)
                                    ? AppColors.darkText
                                    : AppColors.primary,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const Spacer(),
                            // Compact-bar actions fade in as the hero
                            // collapses (expanded ones sit in the
                            // greeting row below).
                            IgnorePointer(
                              ignoring: t < 0.5,
                              child: Opacity(
                                opacity: t,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _bellButton(38),
                                    const SizedBox(width: 8),
                                    _avatarButton(38),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Greeting + stats: expanded only, fade and
                        // slide away while collapsing.
                        IgnorePointer(
                          ignoring: t > 0.5,
                          child: Opacity(
                            opacity: heroOpacity,
                            child: Transform.translate(
                              offset: Offset(0, -14 * t),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                                AppLocalizations.of(context)!
                                                    .greeting,
                                                style: TextStyle(
                                                    color: AppColors.mutedOf(
                                                        context),
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                            const SizedBox(height: 4),
                                            Text(
                                              AppLocalizations.of(context)!
                                                  .greetingQuestion,
                                              style: TextStyle(
                                                  color:
                                                      AppColors.isDark(context)
                                                          ? AppColors.darkText
                                                          : AppColors.primary,
                                                  fontSize: 25,
                                                  height: 1.15,
                                                  letterSpacing: -0.4,
                                                  fontWeight: FontWeight.w800),
                                            ),
                                            Container(
                                              margin:
                                                  const EdgeInsets.only(top: 7),
                                              width: 92,
                                              height: 5,
                                              decoration: BoxDecoration(
                                                color: AppColors.accent,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      _bellButton(44),
                                      const SizedBox(width: 10),
                                      _avatarButton(44),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Wrap: DE/NL pill labels overflowed
                                  // 320dp (and 360dp at 1.3 text scale).
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    children: [
                                      _statPill(
                                        Icons.volunteer_activism_rounded,
                                        _radiusKm == null
                                            ? AppLocalizations.of(context)!
                                                .openRequestsCount(
                                                    _filteredRequests().length)
                                            : AppLocalizations.of(context)!
                                                .listingsWithinKm(
                                                    _filteredRequests().length,
                                                    _radiusKm!),
                                      ),
                                      Semantics(
                                        button: true,
                                        label:
                                            '${_myApplications.length} ${AppLocalizations.of(context)!.statInterests}',
                                        child: GestureDetector(
                                          onTap: () => setState(() {
                                            _tab = 3;
                                            _visitedTabs.add(3);
                                          }),
                                          child: _statPill(
                                              Icons.favorite_rounded,
                                              '${_myApplications.length} ${AppLocalizations.of(context)!.statInterests}'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _plainHeader(String title, String subtitle) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        width: double.infinity,
        color: AppColors.isDark(context)
            ? AppColors.darkBackground
            : AppColors.background,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: AppColors.isDark(context)
                          ? AppColors.darkText
                          : AppColors.primary,
                      fontSize: 26,
                      letterSpacing: -0.4,
                      fontWeight: FontWeight.w800)),
              Container(
                margin: const EdgeInsets.only(top: 7, bottom: 8),
                width: 72,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Text(subtitle,
                  style: TextStyle(
                      color: AppColors.mutedOf(context), fontSize: 13.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statPill(IconData icon, String label) {
    return Container(
      // ~48dp tall: the interests pill is a tap target. (No
      // alignment/constraints: that stretched pills full-width.)
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? AppColors.darkSurface
            : Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.accentText, size: 16),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: AppColors.textOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(int count) {
    final text = AppColors.textOf(context);
    final l10n = AppLocalizations.of(context)!;
    final sortOptions = <(String, String, IconData)>[
      ('new', l10n.sortNewest, Icons.new_releases_outlined),
      ('soon', l10n.sortEndingSoon, Icons.hourglass_bottom_rounded),
      ('distance', l10n.sortDistance, Icons.near_me_outlined),
    ];
    final currentSort = sortOptions.firstWhere((o) => o.$1 == _sort,
        orElse: () => sortOptions.first);
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  l10n.activeRequests,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700, color: text),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryOf(context)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<String>(
          tooltip: l10n.sortTooltip,
          initialValue: _sort,
          onSelected: (v) => setState(() => _sort = v),
          itemBuilder: (_) => [
            for (final o in sortOptions)
              PopupMenuItem(
                value: o.$1,
                child: Row(
                  children: [
                    Icon(o.$3,
                        size: 18,
                        color: o.$1 == _sort
                            ? AppColors.primaryOf(context)
                            : AppColors.mutedOf(context)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(o.$2)),
                    if (o.$1 == _sort)
                      Icon(Icons.check_rounded,
                          size: 18, color: AppColors.primaryOf(context)),
                  ],
                ),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.softOf(context),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort_rounded,
                    size: 15, color: AppColors.mutedOf(context)),
                const SizedBox(width: 5),
                Text(
                  currentSort.$2,
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOf(context)),
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_drop_down_rounded,
                    size: 17, color: AppColors.mutedOf(context)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (DemoStore.instance.demoMode)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              AppLocalizations.of(context)!.demoMode,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.amberText),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentSearches() {
    if (!_searchFocus.hasFocus ||
        _query.isNotEmpty ||
        _recentSearches.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_rounded, size: 16, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.recentSearches,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: muted),
                ),
              ),
              TextButton(
                onPressed: _clearRecentSearches,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  textStyle: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                child: Text(l10n.clearRecentSearches),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final query in _recentSearches)
                InputChip(
                  avatar: Icon(Icons.history_rounded, size: 15, color: muted),
                  label: Text(query),
                  onPressed: () => _applyRecentSearch(query),
                  onDeleted: () => _removeRecentSearch(query),
                  deleteIconColor: muted,
                  backgroundColor: AppColors.softOf(context),
                  side: BorderSide(color: AppColors.borderOf(context)),
                  labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOf(context)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final muted = AppColors.mutedOf(context);
    final l10n = AppLocalizations.of(context)!;
    final canSave = _query.isNotEmpty ||
        _category != 'all' ||
        (_kindFilter != 'all' && _kindFilter != 'favorites') ||
        _radiusKm != null;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocus,
            textInputAction: TextInputAction.search,
            onSubmitted: _commitRecentSearch,
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 250), () {
                if (!mounted) return;
                setState(() => _query = v.trim().toLowerCase());
              });
            },
            decoration: InputDecoration(
              hintText: l10n.searchRequestsHint,
              hintStyle: TextStyle(color: muted),
              prefixIcon: Icon(Icons.search_rounded, color: muted),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: l10n.clearSearch,
                      icon: Icon(Icons.close_rounded, color: muted),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.saveSearch,
          icon: Icon(Icons.bookmark_add_outlined,
              color: canSave ? AppColors.primary : muted),
          onPressed: canSave ? _saveCurrentSearch : null,
        ),
        IconButton(
          tooltip: l10n.savedSearches,
          icon: Icon(Icons.bookmarks_outlined, color: muted),
          onPressed: _openSavedSearches,
        ),
      ],
    );
  }

  /// iOS Safari has no install prompt API: a dismissible hint
  /// opens the Add-to-Home-Screen instruction sheet.
  Widget _buildInstallHint() {
    if (!kIsWeb ||
        !isIosSafari ||
        isStandalonePwa ||
        DemoStore.instance.installHintDismissed) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.softOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          const Icon(Icons.install_mobile_rounded,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.installHintBody,
              style:
                  TextStyle(fontSize: 12.5, color: AppColors.textOf(context)),
            ),
          ),
          TextButton(
            onPressed: () => showInstallSheet(context),
            child: Text(l10n.installNow),
          ),
          IconButton(
            tooltip: l10n.installDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
            onPressed: () =>
                setState(() => DemoStore.instance.setInstallHintDismissed()),
          ),
        ],
      ),
    );
  }

  Widget _buildKindFilter() {
    final l10n = AppLocalizations.of(context)!;
    final options = <(String, String, IconData)>[
      ('all', l10n.categoryAll, Icons.grid_view_rounded),
      ('request', l10n.filterRequests, Icons.front_hand_rounded),
      ('offer', l10n.filterOffers, Icons.volunteer_activism_rounded),
      ('favorites', l10n.favorites, Icons.favorite_rounded),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.softOf(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: options.map((o) {
          final selected = _kindFilter == o.$1;
          return Expanded(
            child: Semantics(
              button: true,
              selected: selected,
              label: o.$2,
              child: GestureDetector(
                onTap: () => setState(() => _kindFilter = o.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.surfaceOf(context)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(o.$3,
                          size: 16,
                          color: selected
                              ? AppColors.primaryOf(context)
                              : AppColors.mutedOf(context)),
                      const SizedBox(width: 5),
                      Flexible(
                          child: Text(
                        o.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.primaryOf(context)
                              : AppColors.mutedOf(context),
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryChips() {
    final cats = ['all', ...kCategories];
    final surface = AppColors.surfaceOf(context);
    final text = AppColors.textOf(context);
    final border = AppColors.borderOf(context);
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = cats[i];
          final selected = _category == c;
          return Semantics(
            button: true,
            selected: selected,
            label: localizedCategory(context, c),
            child: GestureDetector(
              onTap: () => setState(() => _category = c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                constraints: const BoxConstraints(minHeight: 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border:
                      Border.all(color: selected ? AppColors.primary : border),
                ),
                child: Row(
                  children: [
                    if (c != 'all') ...[
                      Icon(categoryStyle(c).icon,
                          size: 16,
                          color:
                              selected ? Colors.white : categoryStyle(c).color),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      localizedCategory(context, c),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNearbyToggle() {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    final loc =
        _profile.city.isNotEmpty ? _profile.city : _profile.locationLabel;
    Widget chip(String label, int? value) {
      final selected = _radiusKm == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) {
            if (value != null && !_hasProfileLocation) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content:
                      Text(AppLocalizations.of(context)!.radiusNeedsLocation)));
            }
            setState(() => _radiusKm = value);
          },
          selectedColor: AppColors.primary.withOpacity(0.16),
          checkmarkColor: AppColors.primaryOf(context),
          labelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primaryOf(context) : muted,
          ),
          backgroundColor: AppColors.softOf(context),
          side: BorderSide(color: AppColors.borderOf(context)),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Icon(Icons.near_me_outlined, size: 15, color: muted),
          const SizedBox(width: 5),
          Text(
            loc.isEmpty ? l10n.radiusAll : l10n.nearMe(loc),
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: muted),
          ),
          const SizedBox(width: 10),
          chip(l10n.radiusAll, null),
          chip(l10n.radiusKm(5), 5),
          chip(l10n.radiusKm(25), 25),
          chip(l10n.radiusKm(50), 50),
          chip(l10n.radiusKm(100), 100),
          if (!_hasProfileLocation)
            TextButton.icon(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(
                      builder: (_) => const ProfileEditScreen()))
                  .then((_) => _loadProfile()),
              icon: const Icon(Icons.my_location_rounded, size: 15),
              label: Text(l10n.setMyCity),
              style: TextButton.styleFrom(
                textStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }

  /// "My communities" feed filter + discovery entry. The chip only
  /// filters listings posted into communities the user joined.
  Widget _buildCommunitiesRow() {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Icon(Icons.groups_outlined, size: 16, color: muted),
          const SizedBox(width: 5),
          FilterChip(
            label: Text(l10n.myCommunitiesFilter),
            selected: _myCommunitiesOnly,
            onSelected: (v) => setState(() => _myCommunitiesOnly = v),
            selectedColor: AppColors.primary.withOpacity(0.16),
            checkmarkColor: AppColors.primaryOf(context),
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _myCommunitiesOnly ? AppColors.primaryOf(context) : muted,
            ),
            backgroundColor: AppColors.softOf(context),
            side: BorderSide(color: AppColors.borderOf(context)),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CommunitiesScreen()),
            ),
            icon: const Icon(Icons.explore_outlined, size: 16),
            label: Text(l10n.communitiesTitle),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryOf(context),
              textStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  /// Demo mode: clear sign-up call to action (demo data is sample
  /// data; connecting for real needs an account).
  Widget _buildDemoBanner() {
    if (!DemoStore.instance.demoMode) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary
            .withOpacity(AppColors.isDark(context) ? 0.20 : 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.35)),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final body = Text(l10n.demoBannerBody,
            style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: AppColors.textOf(context)));
        final cta = FilledButton(
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const SignupScreen())),
          child: Text(l10n.demoSignUpCta),
        );
        // Large font scales squeeze the text into a column of
        // single words beside the button; stack instead.
        if (constraints.maxWidth < 520 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.15) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [body, const SizedBox(height: 10), cta],
          );
        }
        return Row(
          children: [
            Icon(Icons.explore_rounded,
                color: AppColors.primaryOf(context), size: 22),
            const SizedBox(width: 10),
            Expanded(child: body),
            const SizedBox(width: 10),
            cta,
          ],
        );
      }),
    );
  }

  Widget _buildVerifyBanner() {
    if (DemoStore.instance.demoMode || _verifyBannerDismissed) {
      return const SizedBox.shrink();
    }
    final user = currentFirebaseUser();
    if (user == null || user.emailVerified) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    // Banner background is always cream, so text stays dark in
    // both themes (theme text would be white-on-cream in dark).
    const text = Color(0xFF4E342E);
    const muted = Color(0xFF6D4C41);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mark_email_unread_outlined,
                  color: AppColors.accentText, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.verifyEmailTitle,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: text)),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: Icon(Icons.close_rounded, size: 18, color: muted),
                onPressed: () => setState(() => _verifyBannerDismissed = true),
              ),
            ],
          ),
          Text(l10n.verifyEmailBody,
              style: TextStyle(fontSize: 12.5, color: muted, height: 1.35)),
          const SizedBox(height: 10),
          Row(
            children: [
              FilledButton(
                onPressed: _verifyBusy
                    ? null
                    : () async {
                        setState(() => _verifyBusy = true);
                        try {
                          await ref
                              .read(authRepositoryProvider)
                              .sendEmailVerification();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.verifyEmailSent)));
                        } catch (_) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.verifyEmailPending)));
                        } finally {
                          if (mounted) setState(() => _verifyBusy = false);
                        }
                      },
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentText),
                child: Text(l10n.verifyEmailResend),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _verifyBusy
                    ? null
                    : () async {
                        setState(() => _verifyBusy = true);
                        var verified = false;
                        try {
                          verified = await ref
                              .read(authRepositoryProvider)
                              .reloadEmailVerified();
                        } catch (_) {}
                        if (!mounted) return;
                        setState(() => _verifyBusy = false);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(verified
                                ? l10n.verifyEmailDone
                                : l10n.verifyEmailPending)));
                        if (verified) _loadProfile();
                      },
                child: Text(l10n.verifyEmailCheck),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _animatedCard(int index, RequestModel r) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('${r.id}-$index'),
      tween: Tween(begin: 0, end: 1),
      // Cap the stagger so cards revealed by pagination do not
      // animate for seconds.
      duration: Duration(milliseconds: 320 + (index > 8 ? 8 : index) * 70),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: child,
          ),
        );
      },
      child: RequestCard(
        request: r,
        matchLabel: _matchLabel(r),
        distanceLabel: _distanceKm(r) == null
            ? null
            : AppLocalizations.of(context)!.mapDistanceKm(_distanceKm(r)! < 1
                ? '<1'
                : _distanceKm(r)! < 10
                    ? _distanceKm(r)!.toStringAsFixed(1)
                    : _distanceKm(r)!.round().toString()),
        showInterestButton: r.ownerId != _uid,
        isOwn: r.ownerId == _uid,
        myStatus: _myStatusFor(r.id),
        onStatusTap: () {
          final app = _myApplicationFor(r.id);
          if (app == null) return;
          if (app.status == ApplicationStatus.chatting ||
              app.status == ApplicationStatus.active ||
              app.status == ApplicationStatus.completed) {
            if (r.isGroup && app.status != ApplicationStatus.chatting) {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => GroupChatScreen(request: r)));
            } else {
              _openChat(app);
            }
          } else {
            _openDetail(r);
          }
        },
        isFavorite: _favorites.contains(r.id),
        onFavoriteToggle: r.ownerId == _uid
            ? null
            : () => ref
                .read(personalRepositoryProvider)
                .setFavorite(_uid, r.id, !_favorites.contains(r.id)),
        onInterest: () => _interest(r),
        onTap: () => _openDetail(r),
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    final favorites = _kindFilter == 'favorites';
    return Center(
      child: EmptyState(
        icon: favorites
            ? Icons.favorite_border_rounded
            : Icons.volunteer_activism_rounded,
        title: favorites ? l10n.noFavoritesYet : l10n.noRequestsFound,
        hint: favorites ? l10n.noFavoritesHint : l10n.noRequestsHint,
        actionLabel: favorites
            ? l10n.browseListings
            : (_filtersActive ? l10n.clearAllFilters : l10n.addRequest),
        actionIcon: favorites
            ? Icons.explore_rounded
            : (_filtersActive
                ? Icons.filter_alt_off_rounded
                : Icons.add_rounded),
        onAction: favorites
            ? () => setState(() => _kindFilter = 'all')
            : (_filtersActive ? _clearAllFilters : _showAddDialog),
      ),
    );
  }

  void _selectTab(int i) => setState(() {
        _tab = i;
        _visitedTabs.add(i);
      });

  Widget _desktopRail(AppLocalizations l10n) {
    final destinations = <(IconData, IconData, String)>[
      (Icons.home_outlined, Icons.home_rounded, l10n.navHome),
      (Icons.event_outlined, Icons.event_rounded, l10n.navEvents),
      (Icons.map_outlined, Icons.map_rounded, l10n.navMap),
      (Icons.handshake_outlined, Icons.handshake_rounded, l10n.navConnections),
      (Icons.person_outline_rounded, Icons.person_rounded, l10n.navProfile),
    ];
    return Container(
      width: 232,
      color: AppColors.surfaceOf(context),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BrandLogoRow(size: 40),
          const SizedBox(height: 28),
          for (var i = 0; i < destinations.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: _tab == i
                    ? (AppColors.isDark(context)
                        ? AppColors.primaryLight.withOpacity(0.18)
                        : AppColors.sage)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  onTap: () => _selectTab(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13),
                    child: Row(
                      children: [
                        Icon(
                            _tab == i ? destinations[i].$2 : destinations[i].$1,
                            color: _tab == i
                                ? AppColors.primaryOf(context)
                                : AppColors.mutedOf(context)),
                        const SizedBox(width: 12),
                        Text(destinations[i].$3,
                            style: TextStyle(
                              fontWeight:
                                  _tab == i ? FontWeight.w800 : FontWeight.w600,
                              color: _tab == i
                                  ? AppColors.primaryOf(context)
                                  : AppColors.textOf(context),
                            )),
                        if (i == 3 && _totalUnread > 0) ...[
                          const Spacer(),
                          Badge(label: Text('$_totalUnread')),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          FilledButton.icon(
            onPressed: _showAddDialog,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accentText,
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addRequest),
          ),
          const SizedBox(height: 14),
          const InviteQrCard(),
        ],
      ),
    );
  }

  Widget _rightRail(AppLocalizations l10n) {
    final counts = <String, int>{};
    for (final r in _allRequests.where((r) => r.isOpen)) {
      counts[r.offerCategory] = (counts[r.offerCategory] ?? 0) + 1;
    }
    final top = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _digestCard(l10n),
          const SizedBox(height: 18),
          Text(l10n.category,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOf(context))),
          const SizedBox(height: 10),
          for (final e in top.take(6))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(categoryStyle(e.key).icon,
                  color: categoryStyle(e.key).color),
              title: Text(localizedCategory(context, e.key)),
              trailing: Text('${e.value}',
                  style: TextStyle(color: AppColors.mutedOf(context))),
              onTap: () => setState(() => _category = e.key),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CommunitiesScreen())),
            icon: const Icon(Icons.groups_rounded),
            label: Text(l10n.communitiesTitle),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SavedSearchesScreen())),
            icon: const Icon(Icons.bookmark_outline_rounded),
            label: Text(l10n.savedSearches),
          ),
        ],
      ),
    );
  }

  /// Weekly neighbourhood pulse: live counts, no tracking.
  Widget _digestCard(AppLocalizations l10n) {
    final now = DateTime.now();
    final open = _allRequests.where((r) => r.isOpen).length;
    final events = _allRequests
        .where((r) =>
            r.isOpen &&
            r.isEvent &&
            r.eventStartsAt!.isAfter(now) &&
            r.eventStartsAt!.isBefore(now.add(const Duration(days: 7))))
        .length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.waves_rounded, color: AppColors.accent),
              const SizedBox(width: 8),
              Text(l10n.digestTitle,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.digestBody(open, events, _myCommunityIds.length),
            style: const TextStyle(color: Colors.white, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildEvents() {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final events = _allRequests
        .where((r) =>
            r.isOpen &&
            r.isGroup &&
            (r.eventStartsAt == null || r.eventStartsAt!.isAfter(now)))
        .toList()
      ..sort((a, b) {
        final ad = a.eventStartsAt, bd = b.eventStartsAt;
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
            child: _plainHeader(l10n.eventsTitle, l10n.eventsSubtitle)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          sliver: SliverList.list(
            children: [
              _digestCard(l10n),
              const SizedBox(height: 18),
              if (_loading)
                ...List.generate(3, (_) => const ShimmerCard())
              else if (events.isEmpty)
                EmptyState(
                  icon: Icons.event_outlined,
                  title: l10n.eventsEmpty,
                  actionLabel: l10n.addRequest,
                  onAction: _showAddDialog,
                )
              else
                for (var i = 0; i < events.length; i++) ...[
                  if (events[i].eventStartsAt != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.event_rounded,
                              size: 18, color: AppColors.accentText),
                          const SizedBox(width: 8),
                          Text(
                            _eventDateLabel(events[i].eventStartsAt!),
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textOf(context)),
                          ),
                          if (!events[i].isFull && events[i].capacity > 0) ...[
                            const SizedBox(width: 10),
                            Text(
                              l10n.placesLeft(
                                  events[i].capacity - events[i].acceptedCount),
                              style: TextStyle(
                                  color: AppColors.mutedOf(context),
                                  fontSize: 13),
                            ),
                          ],
                        ],
                      ),
                    ),
                  _animatedCard(i, events[i]),
                ],
            ],
          ),
        ),
      ],
    );
  }

  String _eventDateLabel(DateTime d) {
    final locale = Localizations.localeOf(context).toString();
    return '${_weekday(d, locale)} ${d.day}.${d.month}.${d.year} · '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  String _weekday(DateTime d, String locale) {
    const names = {
      'tr': ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
      'nl': ['ma', 'di', 'wo', 'do', 'vr', 'za', 'zo'],
      'de': ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'],
      'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    };
    final list = names[locale.split('_').first] ?? names['en']!;
    return list[d.weekday - 1];
  }

  Widget _buildMap() {
    return Column(
      children: [
        _plainHeader(
          AppLocalizations.of(context)!.nearbyRequests,
          AppLocalizations.of(context)!.nearbyRequestsHint,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListingMap(
              // Same filtered set as the feed (kind/category/search/
              // radius/favorites), so the map never shows listings
              // the user just filtered out.
              requests: _filteredRequests(),
              onTapRequest: _openDetail,
              centerLat: _profile.latitude ?? 0,
              centerLng: _profile.longitude ?? 0,
              centerLabel: _profile.countryCode.isNotEmpty
                  ? '${_profile.city}, ${_profile.countryCode}'
                  : _profile.locationLabel,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnections() {
    final l10n = AppLocalizations.of(context)!;
    // Own applications plus owner-side connections, sorted by last
    // message activity, newest first.
    final apps = _applications
        .where((a) =>
            // Completed archive deleted from my own view stays
            // hidden until a reopen is accepted (accept unhides).
            !(a.status == 'completed' &&
                a.chatReopenState != ChatReopenState.open &&
                a.archiveHiddenFor.contains(_uid)) &&
            (a.applicantId == _uid || a.ownerId == _uid))
        .toList()
      ..sort((a, b) {
        final ka = _threadKeyFor(a);
        final kb = _threadKeyFor(b);
        final actA = connectionActivity(
            ka == null ? const [] : (_threadMessages[ka] ?? const []),
            a.createdAt);
        final actB = connectionActivity(
            kb == null ? const [] : (_threadMessages[kb] ?? const []),
            b.createdAt);
        return actB.compareTo(actA);
      });
    final counts = statusCounts(apps, (a) => connectionBucket(a.status));
    // A just-sent interest lives in Waiting; don't open on an empty
    // Active bucket when everything is waiting.
    final effectiveFilter = (!_connFilterTouched &&
            (counts[ApplicationStatus.active] ?? 0) == 0 &&
            (counts['waiting'] ?? 0) > 0)
        ? 'waiting'
        : _connFilter;
    final filtered = apps
        .where((a) => connectionBucket(a.status) == effectiveFilter)
        .toList();
    final groups = groupByListing(filtered, (a) => a.requestId);
    final groupIds = groups.keys.toList();
    _connFilteredCount = groupIds.length;
    if (_connAutoLoadBucket != effectiveFilter) {
      _connAutoLoadBucket = effectiveFilter;
      _connAutoLoadsUsed = 0;
    }
    // A bucket with too few loaded groups may have older
    // connections in unfetched pages; auto-load (bounded) so the
    // bucket and its chip count are not silently truncated.
    if (shouldAutoLoadMore(
      filtersActive: true,
      resultCount: groupIds.length,
      revealWindow: PageSizes.connectionsReveal,
      hasMore: ref.read(applicationRepositoryProvider).hasMoreApplications,
      loadingMore: _loadingMoreApps,
      autoLoadsUsed: _connAutoLoadsUsed,
    )) {
      _connAutoLoadsUsed++;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadMoreApps());
    }
    final connVisible = _connVisibleCount < groupIds.length
        ? _connVisibleCount
        : groupIds.length;
    final connHasMore = connVisible < groupIds.length ||
        ref.read(applicationRepositoryProvider).hasMoreApplications;

    Widget chip(String bucket, String label) {
      final selected = effectiveFilter == bucket;
      return ChoiceChip(
        label: Text('$label (${counts[bucket] ?? 0})'),
        selected: selected,
        onSelected: (_) => setState(() {
          _connFilter = bucket;
          _connFilterTouched = true;
          _connVisibleCount = PageSizes.connectionsReveal;
          _connAutoLoadsUsed = 0;
        }),
      );
    }

    return Column(
      children: [
        _plainHeader(l10n.navConnections, l10n.connectionsSubtitle),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          // Wrap, not Row: at large text scales the three chips
          // overflow a fixed row (seen at font_scale 1.3).
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              chip(ApplicationStatus.active, l10n.connFilterActive),
              chip('waiting', l10n.connFilterWaiting),
              chip('finished', l10n.connFilterFinished),
            ],
          ),
        ),
        Expanded(
          child: _appsError && apps.isEmpty
              ? ErrorState(onRetry: _retryApplications)
              : filtered.isEmpty
                  ? Center(
                      child: EmptyState(
                        icon: Icons.handshake_outlined,
                        title: l10n.noConnectionsYet,
                        hint: l10n.noConnectionsHint,
                        actionLabel: l10n.browseListings,
                        actionIcon: Icons.explore_rounded,
                        onAction: () => setState(() => _tab = 0),
                      ),
                    )
                  : ListView.builder(
                      controller: _connScroll,
                      padding: const EdgeInsets.all(20),
                      itemCount: connVisible + (connHasMore ? 1 : 0),
                      itemBuilder: (ctx, i) {
                        if (i >= connVisible) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: OutlinedButton(
                              onPressed: _loadingMoreApps
                                  ? null
                                  : () {
                                      if (connVisible < groupIds.length) {
                                        setState(() => _connVisibleCount +=
                                            PageSizes.connectionsReveal);
                                      } else {
                                        _loadMoreApps();
                                      }
                                    },
                              child: _loadingMoreApps
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : Text(l10n.feedShowMore(
                                      PageSizes.connectionsReveal)),
                            ),
                          );
                        }
                        final rows = groups[groupIds[i]]!;
                        // Single person: plain card, no header.
                        if (rows.length == 1) {
                          return _connectionCard(rows.first);
                        }
                        return _connectionGroup(groupIds[i], rows);
                      },
                    ),
        ),
      ],
    );
  }

  String _statusLabel(String status) {
    final l10n = AppLocalizations.of(context)!;
    return switch (status) {
      ApplicationStatus.pending => l10n.statusPending,
      ApplicationStatus.waitlisted => l10n.waitlisted,
      ApplicationStatus.chatting => l10n.statusChatting,
      ApplicationStatus.active => l10n.statusActive,
      'completed' => l10n.completed,
      ApplicationStatus.rejected => l10n.statusRejected,
      ApplicationStatus.notSelected => l10n.statusNotSelected,
      ApplicationStatus.withdrawn => l10n.statusWithdrawn,
      _ => status,
    };
  }

  /// Full status label for a connection row, including the
  /// reopen-requested archive state. Group headers use the same
  /// labels so summaries never show raw status strings.
  String _connStatusLabel(ApplicationModel app) {
    final l10n = AppLocalizations.of(context)!;
    if (app.status == 'completed' &&
        app.chatReopenState == ChatReopenState.requested) {
      return l10n.chatMessageAgain;
    }
    if (app.status == ApplicationStatus.removed) {
      return l10n.connStatusRemoved;
    }
    return _statusLabel(app.status);
  }

  /// One-line explanation of what the status means for this
  /// viewer (owner vs applicant), plus the listing's own
  /// expired/closed state when it differs.
  String _connStatusHint(ApplicationModel app, RequestModel? req) {
    final l10n = AppLocalizations.of(context)!;
    final mine = app.applicantId == _uid;
    final base = switch (app.status) {
      ApplicationStatus.pending =>
        mine ? l10n.connHintPendingApplicant : l10n.connHintPendingOwner,
      ApplicationStatus.chatting => l10n.connHintChatting,
      ApplicationStatus.active => l10n.connHintActive,
      ApplicationStatus.waitlisted =>
        mine ? l10n.connHintWaitlisted : l10n.connHintWaitlistedOwner,
      ApplicationStatus.rejected =>
        mine ? l10n.connHintRejected : l10n.connHintRejectedOwner,
      ApplicationStatus.notSelected => l10n.connHintNotSelected,
      ApplicationStatus.withdrawn => l10n.connHintWithdrawn,
      ApplicationStatus.removed => l10n.connHintRemoved,
      'completed' => app.chatReopenState == ChatReopenState.requested
          ? l10n.connHintReopenRequested
          : l10n.connHintCompleted,
      _ => '',
    };
    final listingNote = switch (req?.status) {
      'expired' => l10n.connHintListingExpired,
      'closed' => l10n.connHintListingClosed,
      _ => '',
    };
    if (listingNote.isEmpty || app.status == 'completed') return base;
    return base.isEmpty ? listingNote : '$base $listingNote';
  }

  /// One listing with several people: collapsible header with
  /// title, per-status counts and summed unread badge; expanded
  /// shows the person rows with their existing actions.
  Widget _connectionGroup(String requestId, List<ApplicationModel> rows) {
    final req = _requestById(requestId);
    final style = categoryStyle(req?.offerCategory ?? 'other');
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    final expanded = _expandedConnGroups.contains(requestId);
    final unread =
        rows.fold<int>(0, (sum, a) => sum + _threadUnread(_threadKeyFor(a)));
    final summary = statusCounts(rows, _connStatusLabel)
        .entries
        .map((e) => '${e.value} ${e.key}')
        .join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            onTap: () => setState(() {
              if (expanded) {
                _expandedConnGroups.remove(requestId);
              } else {
                _expandedConnGroups.add(requestId);
              }
            }),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: style.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(style.icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          button: true,
                          label: req?.title ??
                              AppLocalizations.of(context)!.requestFallback,
                          child: GestureDetector(
                            onTap: () => _openConnectionListing(req),
                            child: Text(
                              req?.title ??
                                  AppLocalizations.of(context)!.requestFallback,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: text,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.borderOf(context)),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(summary,
                            style: TextStyle(fontSize: 12.5, color: muted)),
                      ],
                    ),
                  ),
                  if (unread > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.badgeRed,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('$unread',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: muted,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 2),
              child: Column(
                children: [
                  for (final a in rows) _connectionCard(a, grouped: true)
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _withdraw(ApplicationModel app) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.withdrawConfirmTitle),
        content: Text(l10n.withdrawConfirmBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(app.status == ApplicationStatus.active
                  ? l10n.giveUpSpot
                  : l10n.withdrawInterest)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final req = _requestById(app.requestId);
    final wasActive = app.status == ApplicationStatus.active;
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(app.id, ApplicationStatus.withdrawn);
    // Retract the owner's "New interest" notice so withdraw +
    // re-interest leaves exactly one fresh notification.
    await ref
        .read(notificationRepositoryProvider)
        .removeNotification(app.ownerId, 'interest_${app.requestId}_$_uid');
    await ref.read(notificationRepositoryProvider).notify(
          recipientId: app.ownerId,
          type: NotificationType.applicantWithdrawn,
          actorId: _uid,
          actorName: _profile.name,
          listingId: app.requestId,
          listingTitle: req?.title ?? '',
          applicationId: app.id,
        );
    if (wasActive) {
      for (final w in _applications.where((a) =>
          a.requestId == app.requestId &&
          a.status == ApplicationStatus.waitlisted)) {
        await ref.read(notificationRepositoryProvider).notify(
              recipientId: w.applicantId,
              type: NotificationType.spotOpened,
              actorId: _uid,
              actorName: _profile.name,
              listingId: app.requestId,
              listingTitle: req?.title ?? '',
              applicationId: w.id,
            );
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.withdrawnSnack)));
  }

  String? _previewLine(ApplicationModel app) {
    final key = _threadKeyFor(app);
    if (key == null) return null;
    final last = lastMessageOf(_threadMessages[key] ?? const []);
    if (last == null) return null;
    final l10n = AppLocalizations.of(context)!;
    final who = last.senderId == _uid
        ? l10n.previewYou
        : (last.senderName.isNotEmpty ? last.senderName : null);
    final body = last.isPhoto
        ? l10n.photoPreview
        : last.isFile
            ? '${l10n.filePreview} ${last.fileName}'
            : last.text;
    return who == null ? body : '$who: $body';
  }

  String _relativeTime(ApplicationModel app) {
    final key = _threadKeyFor(app);
    final last =
        key == null ? null : lastMessageOf(_threadMessages[key] ?? const []);
    if (last == null) return '';
    final l10n = AppLocalizations.of(context)!;
    final (bucket, value) = relativeBucket(last.createdAt, DateTime.now());
    return switch (bucket) {
      'minutes' => l10n.timeMinutesAgo(value),
      'hours' => l10n.timeHoursAgo(value),
      'days' => l10n.timeDaysAgo(value),
      _ => l10n.timeNow,
    };
  }

  void _resolveApplicantName(ApplicationModel app) {
    if (app.applicantId == _uid || _nameCache.containsKey(app.applicantId)) {
      return;
    }
    _nameCache[app.applicantId] = '';
    if (DemoStore.instance.demoMode) {
      _nameCache[app.applicantId] = switch (app.applicantId) {
        'seed-demo-5' => 'Jonas B.',
        'seed-demo-7' => 'Ayşe K.',
        'seed-demo-8' => 'Marta V.',
        _ => '',
      };
      return;
    }
    ref.read(userRepositoryProvider).getUser(app.applicantId).then((u) {
      if (u != null && mounted) {
        setState(() => _nameCache[app.applicantId] = u.name);
      }
    }).catchError((_) {});
  }

  Widget _connectionCard(ApplicationModel app, {bool grouped = false}) {
    _resolveApplicantName(app);
    final req = _requestById(app.requestId);
    final style = categoryStyle(req?.offerCategory ?? 'other');
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    late String statusLabel;
    late Color statusColor;
    switch (app.status) {
      case ApplicationStatus.pending:
        statusLabel = AppLocalizations.of(context)!.statusPending;
        statusColor = AppColors.adaptive(
            context, const Color(0xFF9C5700), const Color(0xFFFFB74D));
        break;
      case ApplicationStatus.active:
        statusLabel = AppLocalizations.of(context)!.statusActive;
        statusColor = AppColors.primaryOf(context);
        break;
      case 'completed':
        statusLabel = _connStatusLabel(app);
        statusColor = AppColors.adaptive(
            context, const Color(0xFF2E7D32), const Color(0xFFA5D6A7));
        break;
      case ApplicationStatus.rejected:
        statusLabel = AppLocalizations.of(context)!.statusRejected;
        statusColor = AppColors.adaptive(
            context, const Color(0xFFC62828), const Color(0xFFEF9A9A));
        break;
      case ApplicationStatus.waitlisted:
        statusLabel = AppLocalizations.of(context)!.waitlisted;
        statusColor = AppColors.adaptive(
            context, const Color(0xFF6A1B9A), const Color(0xFFCE93D8));
        break;
      case ApplicationStatus.chatting:
        statusLabel = AppLocalizations.of(context)!.statusChatting;
        statusColor = AppColors.adaptive(
            context, const Color(0xFF006064), const Color(0xFF4DD0E1));
        break;
      case ApplicationStatus.notSelected:
        statusLabel = AppLocalizations.of(context)!.statusNotSelected;
        statusColor = muted;
        break;
      case ApplicationStatus.removed:
        statusLabel = AppLocalizations.of(context)!.connStatusRemoved;
        statusColor = AppColors.adaptive(
            context, const Color(0xFFC62828), const Color(0xFFEF9A9A));
        break;
      case ApplicationStatus.withdrawn:
        statusLabel = AppLocalizations.of(context)!.statusWithdrawn;
        statusColor = muted;
        break;
      default:
        statusLabel = app.status;
        statusColor = muted;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: style.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(style.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (grouped)
                      LiveNameText(
                        uid: app.applicantId == _uid
                            ? (req?.ownerId ?? '')
                            : app.applicantId,
                        fallback: app.applicantId == _uid
                            ? (req?.ownerName ?? '')
                            : (_nameCache[app.applicantId] ?? ''),
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: text),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      Semantics(
                        button: true,
                        label: req?.title ??
                            AppLocalizations.of(context)!.requestFallback,
                        child: GestureDetector(
                          onTap: () => _openConnectionListing(req),
                          child: (req != null &&
                                  req.ownerId != _uid &&
                                  DemoStore.instance.translateMessages)
                              ? TranslatableText(
                                  original: req.title,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: text,
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          AppColors.borderOf(context)),
                                  mutedColor: muted,
                                  maxLines: 2,
                                  showLoading: false,
                                )
                              : Text(
                                  req?.title ??
                                      AppLocalizations.of(context)!
                                          .requestFallback,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: text,
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          AppColors.borderOf(context)),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: statusColor),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LiveNameText(
                            uid: app.applicantId == _uid
                                ? (req?.ownerId ?? '')
                                : app.applicantId,
                            fallback: app.applicantId == _uid
                                ? (req?.ownerName ?? '')
                                : (_nameCache[app.applicantId] ?? ''),
                            style: TextStyle(fontSize: 12, color: muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _connStatusHint(app, req),
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ),
                    if (_previewLine(app) != null) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _previewLine(app)!,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: _threadUnread(_threadKeyFor(app)) > 0
                                    ? text
                                    : muted,
                                fontWeight:
                                    _threadUnread(_threadKeyFor(app)) > 0
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _relativeTime(app),
                            style: TextStyle(fontSize: 11, color: muted),
                          ),
                          if (_threadUnread(_threadKeyFor(app)) > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.badgeRed,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${_threadUnread(_threadKeyFor(app))}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (app.status == ApplicationStatus.chatting ||
                  app.status == ApplicationStatus.active ||
                  app.status == 'completed' ||
                  (app.status == ApplicationStatus.waitlisted &&
                      (_threadMessages[_threadKeyFor(app)]?.isNotEmpty ??
                          false)))
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  onPressed: req == null
                      ? null
                      : () => (req.isGroup &&
                              app.status != ApplicationStatus.chatting &&
                              app.status != ApplicationStatus.waitlisted)
                          ? Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => GroupChatScreen(request: req)))
                          : _openChat(app),
                  child: Text(app.status == 'completed' &&
                          app.chatReopenState != ChatReopenState.open
                      ? AppLocalizations.of(context)!.chatArchiveOpen
                      : (req?.isGroup == true &&
                              app.status != ApplicationStatus.chatting &&
                              app.status != ApplicationStatus.waitlisted)
                          ? AppLocalizations.of(context)!.groupChat
                          : AppLocalizations.of(context)!.chat),
                )
              else if ((app.status == ApplicationStatus.pending ||
                      app.status == ApplicationStatus.waitlisted) &&
                  app.ownerId == _uid)
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          MyRequestsScreen(focusListingId: app.requestId))),
                  child: Text(AppLocalizations.of(context)!.reviewInterest),
                )
              else if (app.status == ApplicationStatus.pending ||
                  app.status == ApplicationStatus.waitlisted)
                Chip(
                  avatar: const Icon(Icons.hourglass_top_rounded, size: 15),
                  label: Text(
                    AppLocalizations.of(context)!.waitingForAcceptance,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
          if (app.applicantId == _uid && canWithdraw(app.status))
            TextButton.icon(
              onPressed: () => _withdraw(app),
              icon: const Icon(Icons.undo_rounded, size: 16),
              label: Text(app.status == ApplicationStatus.active
                  ? AppLocalizations.of(context)!.giveUpSpot
                  : AppLocalizations.of(context)!.withdrawInterest),
            ),
        ],
      ),
    );
  }

  /// One source of truth for identity surfaces: the signed-in
  /// account's email/name win over possibly stale profile fields;
  /// demo shows the demo profile's own values (never a fake
  /// placeholder address).
  String get _displayEmail {
    if (DemoStore.instance.demoMode) {
      // Never show the fake seed address as if it were real.
      return _profile.email == 'demo@elver.app' ? '' : _profile.email;
    }
    final authEmail = currentFirebaseUser()?.email ?? '';
    return authEmail.isNotEmpty ? authEmail : _profile.email;
  }

  String get _displayName {
    if (_profile.name.isNotEmpty) return _profile.name;
    return currentFirebaseUser()?.displayName ?? '';
  }

  Widget _buildProfile() {
    final stats = profileStats(
      _applications,
      uid: _uid,
      applicantIdOf: (a) => a.applicantId,
      ownerIdOf: (a) => a.ownerId,
      statusOf: (a) => a.status,
      storedHelpGiven: _profile.helpGiven,
    );
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final rating = _profile.rating;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              shape: BoxShape.circle,
            ),
            child: Text(
              _profile.name.isNotEmpty ? _profile.name.substring(0, 1) : 'E',
              style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _displayName.isEmpty
                ? AppLocalizations.of(context)!.userFallback
                : _displayName,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w700, color: text),
          ),
          const SizedBox(height: 4),
          if (_displayEmail.isNotEmpty)
            Text(
              _displayEmail,
              style: TextStyle(fontSize: 13, color: muted),
            ),
          if (_profile.locationLabel.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on_outlined, size: 14, color: muted),
                const SizedBox(width: 4),
                Text(_profile.locationLabel,
                    style: TextStyle(fontSize: 12, color: muted)),
              ],
            ),
          ],
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(
                    builder: (_) => const ProfileEditScreen()))
                .then((_) => _loadProfile()),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: Text(AppLocalizations.of(context)!.editProfile),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryOf(context),
              side: BorderSide(color: AppColors.primaryOf(context)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
          if (!DemoStore.instance.demoMode &&
              (_profile.emailVerified ||
                  (currentFirebaseUser()?.emailVerified ?? false))) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded,
                    size: 15, color: AppColors.primaryOf(context)),
                const SizedBox(width: 5),
                Text(AppLocalizations.of(context)!.verifiedBadge,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryOf(context))),
              ],
            ),
          ],
          if (_profile.city.isEmpty || _profile.skills.isEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.profileCompleteTitle,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: text)),
                  const SizedBox(height: 4),
                  Text(AppLocalizations.of(context)!.profileCompleteBody,
                      style: TextStyle(
                          fontSize: 12.5, color: muted, height: 1.35)),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(
                            builder: (_) => const ProfileEditScreen()))
                        .then((_) => _loadProfile()),
                    child: Text(
                        AppLocalizations.of(context)!.profileCompleteAction),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                  child: _profileStat('${stats.interests}',
                      AppLocalizations.of(context)!.statInterests)),
              const SizedBox(width: 10),
              Expanded(
                  child: _profileStat('${stats.helps}',
                      AppLocalizations.of(context)!.statHelps)),
              const SizedBox(width: 10),
              Expanded(
                child: StreamBuilder(
                  stream: _ratingsStream,
                  builder: (context, snap) {
                    final list = snap.data ?? const [];
                    final avg = list.isEmpty
                        ? rating
                        : list.fold<int>(0, (s, r) => s + r.stars) /
                            list.length;
                    final label = avg > 0
                        ? '${avg.toStringAsFixed(1)}${list.isEmpty ? '' : ' (${list.length})'}'
                        : '—';
                    return _profileStat(
                        label, AppLocalizations.of(context)!.statRating);
                  },
                ),
              ),
            ],
          ),
          if (_profile.bio.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(_profile.bio,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, height: 1.45, color: muted)),
          ],
          if (_profile.skills.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final skill in _profile.skills)
                  Chip(
                    avatar: Icon(
                      categoryStyle(kSkillCategory[skill] ?? skill).icon,
                      size: 15,
                      color:
                          categoryStyle(kSkillCategory[skill] ?? skill).color,
                    ),
                    label: Text(localizedSkill(context, skill)),
                  ),
                for (final lang in _profile.languages)
                  Chip(
                    avatar: const Icon(Icons.language_rounded, size: 15),
                    label: Text(lang.toUpperCase()),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          _profileTile(
              Icons.badge_rounded, AppLocalizations.of(context)!.viewProfile,
              () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) =>
                  PublicProfileScreen(uid: _uid, fallbackName: _profile.name),
            ));
          }),
          _profileTile(
              Icons.list_alt_rounded, AppLocalizations.of(context)!.myRequests,
              () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyRequestsScreen()),
            );
          }),
          _profileTile(Icons.groups_rounded,
              AppLocalizations.of(context)!.communitiesTitle, () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CommunitiesScreen()),
            );
          }),
          _profileTile(Icons.notifications_rounded,
              AppLocalizations.of(context)!.notifications, _openNotifications),
          _profileTile(Icons.settings_rounded,
              AppLocalizations.of(context)!.settingsTitle, () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }),
          _profileTile(Icons.logout_rounded,
              AppLocalizations.of(context)!.logOut, _logout),
        ],
      ),
    );
  }

  Widget _profileStat(String value, String label) {
    final muted = AppColors.mutedOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryOf(context)),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: muted)),
        ],
      ),
    );
  }

  Widget _profileTile(IconData icon, String label, VoidCallback onTap) {
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      // Material owns the background so the ListTile ink splash
      // is visible (a DecoratedBox background hid it).
      child: Material(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg)),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary
                  .withOpacity(AppColors.isDark(context) ? 0.22 : 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: AppColors.primaryOf(context), size: 20),
          ),
          title: Text(
            label,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: text),
          ),
          trailing: Icon(Icons.chevron_right_rounded, color: muted),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Pinned search + kind-filter bar under the collapsing hero.
class _StickySearchDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final Color background;
  final double extent;
  const _StickySearchDelegate(
      {required this.child, required this.background, this.extent = 132});

  @override
  double get minExtent => extent;
  @override
  double get maxExtent => extent;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: background, height: extent, child: child);
  }

  @override
  bool shouldRebuild(covariant _StickySearchDelegate old) => true;
}
