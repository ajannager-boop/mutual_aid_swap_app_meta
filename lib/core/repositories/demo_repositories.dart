import 'dart:convert';
import 'dart:typed_data';

import '../chat_file.dart';
import '../chat_presence.dart';
import '../demo/demo_store.dart';
import '../models/application_model.dart';
import '../models/message_model.dart';
import '../models/request_model.dart';
import '../models/reward_model.dart';
import '../models/user_model.dart';
import 'application_repository.dart';
import 'message_repository.dart';
import 'rating_repository.dart';
import 'request_repository.dart';
import 'user_repository.dart';

class DemoRequestRepository implements RequestRepository {
  final _store = DemoStore.instance;

  @override
  Stream<List<RequestModel>> watchRequests() async* {
    // Mirror the Firestore feed: community-only listings render
    // only for members (and their owner).
    List<RequestModel> visible() {
      final mine = _store.communities
          .where((c) => c.isMember(DemoStore.demoUid))
          .map((c) => c.id)
          .toSet();
      return _store.requests
          .where((r) => listingVisibleTo(r,
              uid: DemoStore.demoUid, memberCommunityIds: mine))
          .toList();
    }

    yield visible();
    await for (final _ in _store.changes) {
      yield visible();
    }
  }

  @override
  bool get hasMoreRequests => false;

  @override
  Future<void> loadMoreRequests() async {}

  @override
  void refreshRequests() {}

  @override
  Future<bool> sweepExpiredListing(
    RequestModel listing, {
    required String actorId,
    required String actorName,
  }) async =>
      _store.sweepExpiredListing(listing,
          actorId: actorId, actorName: actorName);

  @override
  Future<RequestModel?> getRequest(String id) async {
    final mine = _store.communities
        .where((c) => c.isMember(DemoStore.demoUid))
        .map((c) => c.id)
        .toSet();
    for (final r in _store.requests) {
      if (r.id == id) {
        return listingVisibleTo(r,
                uid: DemoStore.demoUid, memberCommunityIds: mine)
            ? r
            : null;
      }
    }
    return null;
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
    return _store.addRequest(
      ownerId: ownerId,
      ownerName: ownerName,
      title: title,
      description: description,
      offerCategory: offerCategory,
      subcategory: subcategory,
      kind: kind,
      validDays: validDays,
      locationLabel: locationLabel,
      countryCode: countryCode,
      city: city,
      latitude: latitude,
      longitude: longitude,
      rewardNote: rewardNote,
      ownerVerified: ownerVerified,
      capacity: capacity,
      groupActivity: groupActivity,
      eventStartsAt: eventStartsAt,
      repeatWeekly: repeatWeekly,
      communityId: communityId,
      communityName: communityName,
      visibility: visibility,
    );
  }

  @override
  Future<void> updateRequest(RequestModel request) async =>
      _store.updateRequest(request);

  @override
  Future<void> deleteRequest(String id) async => _store.deleteRequest(id);

  @override
  Future<void> setStatus(String id, String status) async =>
      _store.setRequestStatus(id, status);

  @override
  Future<void> setParticipants(String id, List<String> participants) async =>
      _store.setParticipants(id, participants);
}

class DemoApplicationRepository implements ApplicationRepository {
  final _store = DemoStore.instance;

  @override
  bool get hasMoreApplications => false;

  @override
  Future<void> loadMoreApplications(String uid) async {}

  @override
  void refreshApplications() {}

  @override
  Stream<List<ApplicationModel>> watchApplications(String uid) async* {
    List<ApplicationModel> mine() => _store.applications
        .where((a) => a.applicantId == uid || a.ownerId == uid)
        .toList();
    yield mine();
    await for (final _ in _store.changes) {
      yield mine();
    }
  }

  @override
  Future<bool> apply({
    required String requestId,
    required String ownerId,
    required String applicantId,
    bool waitlist = false,
    String intro = '',
  }) async {
    return _store.applyToRequest(
      requestId: requestId,
      ownerId: ownerId,
      applicantId: applicantId,
      waitlist: waitlist,
      intro: intro,
    );
  }

  @override
  Future<void> setStatus(String applicationId, String status) async {
    _store.setApplicationStatus(applicationId, status);
  }

  @override
  Future<void> requestChatReopen(String applicationId, String uid) async =>
      _store.requestChatReopen(applicationId, uid);

  @override
  Future<void> respondChatReopen(String applicationId, String uid,
          {required bool accept}) async =>
      _store.respondChatReopen(applicationId, uid, accept: accept);

  @override
  Future<void> hideChatArchive(String applicationId, String uid) async =>
      _store.hideChatArchive(applicationId, uid);
}

class DemoMessageRepository implements MessageRepository {
  final _store = DemoStore.instance;

  @override
  Stream<List<MessageModel>> watchMessages(String applicationId,
      {int? limit}) async* {
    List<MessageModel> window() {
      final all = _store.messagesOf(applicationId);
      if (limit == null || all.length <= limit) return all;
      return all.sublist(all.length - limit);
    }

    yield window();
    await for (final _ in _store.changes) {
      yield window();
    }
  }

  @override
  Future<void> sendMessage({
    required String applicationId,
    required String senderId,
    required String text,
  }) async {
    _store.addMessage(applicationId, senderId: senderId, text: text);
    _simulatePartnerPresence(applicationId, senderId);
  }

  @override
  Future<void> sendPhotoMessage({
    required String applicationId,
    required String senderId,
    required Uint8List bytes,
  }) async {
    final msg = _store.addMessage(applicationId,
        senderId: senderId, text: '', kind: 'photo');
    _store.setChatPhoto(msg.id, base64Encode(bytes));
  }

  @override
  Future<void> sendGroupPhotoMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required Uint8List bytes,
  }) async {
    final msg = _store.addGroupMessage(requestId,
        senderId: senderId, senderName: senderName, text: '', kind: 'photo');
    _store.setChatPhoto(msg.id, base64Encode(bytes));
  }

  @override
  Future<Uint8List?> getChatPhoto(String messageId) async {
    final raw = _store.chatPhotos[messageId];
    return raw == null ? null : base64Decode(raw);
  }

  @override
  Future<void> sendFileMessage({
    required String applicationId,
    required String senderId,
    required PickedChatFile file,
  }) async {
    final problem = validateChatFile(file.name, file.size);
    if (problem != null) throw problem;
    final msg = _store.addMessage(applicationId,
        senderId: senderId,
        text: '',
        kind: 'file',
        fileName: file.name,
        fileSize: file.size,
        fileMime: file.mime);
    _store.setChatFile(msg.id, file.name, file.mime, base64Encode(file.bytes));
  }

  @override
  Future<void> sendGroupFileMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required PickedChatFile file,
  }) async {
    final problem = validateChatFile(file.name, file.size);
    if (problem != null) throw problem;
    final msg = _store.addGroupMessage(requestId,
        senderId: senderId,
        senderName: senderName,
        text: '',
        kind: 'file',
        fileName: file.name,
        fileSize: file.size,
        fileMime: file.mime);
    _store.setChatFile(msg.id, file.name, file.mime, base64Encode(file.bytes));
  }

  @override
  Future<ChatFileData?> getChatFile(String messageId) async {
    final raw = _store.chatFiles[messageId];
    if (raw == null) return null;
    final name = sanitizeChatFileName((raw['name'] ?? '').toString());
    final mime = chatFileMimeForName(name);
    final data = raw['data'];
    if (mime == null || data is! String) return null;
    final bytes = base64Decode(data);
    if (bytes.length > kChatFileMaxBytes) return null;
    return ChatFileData(name: name, mime: mime, bytes: bytes);
  }

  @override
  Stream<List<MessageModel>> watchGroupMessages(String requestId,
      {int? limit}) async* {
    List<MessageModel> window() {
      final all = _store.groupMessagesOf(requestId);
      if (limit == null || all.length <= limit) return all;
      return all.sublist(all.length - limit);
    }

    yield window();
    await for (final _ in _store.changes) {
      yield window();
    }
  }

  @override
  Future<void> sendGroupMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    _store.addGroupMessage(requestId,
        senderId: senderId, senderName: senderName, text: text);
    _simulatePartnerPresence('group_$requestId', senderId);
  }

  // Demo presence: the seeded partner "reads" your messages and
  // briefly "types" after you send, so receipts/typing are visible
  // in demo mode exactly as with a real partner.
  void _simulatePartnerPresence(String threadKey, String senderId) {
    if (senderId != DemoStore.demoUid) return;
    final others = <String>{};
    if (threadKey.startsWith('group_')) {
      final reqId = threadKey.substring(6);
      for (final r in _store.requests.where((r) => r.id == reqId)) {
        others.addAll(r.participants.where((p) => p != senderId));
      }
    } else {
      for (final a in _store.applications.where((a) => a.id == threadKey)) {
        others.add(a.ownerId == senderId ? a.applicantId : a.ownerId);
      }
    }
    for (final other in others) {
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        _store.setPresence(
            threadKey,
            other,
            ChatPresence(
              uid: other,
              typingUntil: DateTime.now().add(const Duration(seconds: 3)),
              lastReadAt: DateTime.now(),
            ));
      });
    }
  }

  Stream<List<ChatPresence>> _watchPresence(String threadKey) async* {
    List<ChatPresence> current() =>
        (_store.presence[threadKey] ?? const {}).values.toList();
    yield current();
    await for (final _ in _store.changes) {
      yield current();
    }
  }

  void _writePresence(String threadKey, String uid, String name,
      {bool? typing, bool read = false}) {
    final existing = _store.presence[threadKey]?[uid];
    _store.setPresence(
        threadKey,
        uid,
        ChatPresence(
          uid: uid,
          name: name.isNotEmpty ? name : (existing?.name ?? ''),
          typingUntil: typing == null
              ? existing?.typingUntil
              : (typing ? DateTime.now().add(kTypingWindow) : DateTime.now()),
          lastReadAt: read ? DateTime.now() : existing?.lastReadAt,
        ));
  }

  @override
  Stream<List<MessageModel>> watchCommunityMessages(String communityId,
      {int? limit}) async* {
    List<MessageModel> window() {
      final all = _store.communityMessagesOf(communityId);
      if (limit == null || all.length <= limit) return all;
      return all.sublist(all.length - limit);
    }

    yield window();
    await for (final _ in _store.changes) {
      yield window();
    }
  }

  @override
  Future<void> sendCommunityMessage({
    required String communityId,
    required String senderId,
    required String senderName,
    required String text,
    bool pinned = false,
  }) async {
    _store.addCommunityMessage(communityId,
        senderId: senderId, senderName: senderName, text: text, pinned: pinned);
  }

  @override
  Future<void> sendCommunityPhotoMessage({
    required String communityId,
    required String senderId,
    required String senderName,
    required Uint8List bytes,
  }) async {
    final msg = _store.addCommunityMessage(communityId,
        senderId: senderId, senderName: senderName, text: '', kind: 'photo');
    _store.setChatPhoto(msg.id, base64Encode(bytes));
  }

  @override
  Future<void> sendCommunityFileMessage({
    required String communityId,
    required String senderId,
    required String senderName,
    required PickedChatFile file,
  }) async {
    final problem = validateChatFile(file.name, file.size);
    if (problem != null) throw problem;
    final msg = _store.addCommunityMessage(communityId,
        senderId: senderId,
        senderName: senderName,
        text: '',
        kind: 'file',
        fileName: file.name,
        fileSize: file.size,
        fileMime: file.mime);
    _store.setChatFile(msg.id, file.name, file.mime, base64Encode(file.bytes));
  }

  @override
  Future<void> setCommunityMessagePinned(
      String communityId, String messageId, bool pinned) async {
    _store.setCommunityMessagePinned(communityId, messageId, pinned);
  }

  @override
  Future<void> deleteCommunityMessage(
      String communityId, String messageId) async {
    _store.deleteCommunityMessage(communityId, messageId);
  }

  @override
  Stream<List<ChatPresence>> watchChatPresence(String applicationId) =>
      _watchPresence(applicationId);

  @override
  Stream<List<ChatPresence>> watchGroupPresence(String requestId) =>
      _watchPresence('group_$requestId');

  @override
  Future<void> setChatTyping(
      String applicationId, String uid, String name, bool typing) async {
    _writePresence(applicationId, uid, name, typing: typing);
  }

  @override
  Future<void> setGroupTyping(
      String requestId, String uid, String name, bool typing) async {
    _writePresence('group_$requestId', uid, name, typing: typing);
  }

  @override
  Future<void> markChatReadPresence(
      String applicationId, String uid, String name) async {
    _writePresence(applicationId, uid, name, read: true);
  }

  @override
  Future<void> markGroupReadPresence(
      String requestId, String uid, String name) async {
    _writePresence('group_$requestId', uid, name, read: true);
  }
}

class DemoRatingRepository implements RatingRepository {
  final _store = DemoStore.instance;

  @override
  Future<void> addRating({
    required String applicationId,
    required String requestId,
    required String fromUid,
    required String toUid,
    required int stars,
    String comment = '',
  }) async {
    _store.addRating(
      applicationId: applicationId,
      requestId: requestId,
      fromUid: fromUid,
      toUid: toUid,
      stars: stars,
      comment: comment,
    );
  }

  @override
  Future<bool> hasRated(String applicationId, String fromUid) async =>
      _store.ratings
          .any((r) => r.applicationId == applicationId && r.fromUid == fromUid);

  @override
  Stream<List<RewardModel>> watchRatingsFor(String uid) async* {
    List<RewardModel> current() =>
        _store.ratings.where((r) => r.toUid == uid).toList();
    yield current();
    await for (final _ in _store.changes) {
      yield current();
    }
  }
}

class DemoUserRepository implements UserRepository {
  final _store = DemoStore.instance;

  @override
  Future<UserModel?> getUser(String uid) async {
    if (uid == DemoStore.demoUid) return _store.demoUser();
    // Seed owners: derive a profile from their listings instead of
    // returning the demo user for every uid (wrong-person profile).
    final owned = _store.requests.where((r) => r.ownerId == uid).toList();
    if (owned.isEmpty) return null;
    final first = owned.first;
    return UserModel(
      uid: uid,
      name: first.ownerName,
      email: '',
      locationLabel: first.locationLabel,
      countryCode: first.countryCode,
      city: first.city,
      latitude: first.latitude,
      longitude: first.longitude,
      rating: _store.ratingFor(uid),
    );
  }

  @override
  Future<String> getDisplayName(String uid) async {
    if (uid == DemoStore.demoUid) return _store.profileName;
    return (await getUser(uid))?.name ?? '';
  }

  @override
  Future<void> saveUser(UserModel user) async {
    _store.saveProfile(
      name: user.name,
      email: user.email,
      locationLabel: user.locationLabel,
      countryCode: user.countryCode,
      city: user.city,
      latitude: user.latitude,
      longitude: user.longitude,
      skills: user.skills,
    );
  }
}
