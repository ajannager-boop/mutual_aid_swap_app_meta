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
    yield List<RequestModel>.from(_store.requests);
    await for (final _ in _store.changes) {
      yield List<RequestModel>.from(_store.requests);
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
    DateTime? eventAt,
    bool repeatWeekly = false,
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
      eventAt: eventAt,
      repeatWeekly: repeatWeekly,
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
  Future<void> apply({
    required String requestId,
    required String ownerId,
    required String applicantId,
    bool waitlist = false,
    String intro = '',
  }) async {
    _store.applyToRequest(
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
  Future<void> setRsvp(String applicationId, String rsvp) async {
    _store.setApplicationRsvp(applicationId, rsvp);
  }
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
  Future<UserModel?> getUser(String uid) async => _store.demoUser();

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