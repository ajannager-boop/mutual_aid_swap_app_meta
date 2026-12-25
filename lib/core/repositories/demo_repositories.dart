import '../demo/demo_store.dart';
import '../models/application_model.dart';
import '../models/message_model.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';
import 'application_repository.dart';
import 'message_repository.dart';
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
    String kind = 'request',
    required int validDays,
    String locationLabel = '',
    String countryCode = '',
    String city = '',
    double? latitude,
    double? longitude,
    String rewardNote = '',
  }) async {
    return _store.addRequest(
      ownerId: ownerId,
      ownerName: ownerName,
      title: title,
      description: description,
      offerCategory: offerCategory,
      kind: kind,
      validDays: validDays,
      locationLabel: locationLabel,
      countryCode: countryCode,
      city: city,
      latitude: latitude,
      longitude: longitude,
      rewardNote: rewardNote,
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
}

class DemoApplicationRepository implements ApplicationRepository {
  final _store = DemoStore.instance;

  @override
  Stream<List<ApplicationModel>> watchApplications() async* {
    yield List<ApplicationModel>.from(_store.applications);
    await for (final _ in _store.changes) {
      yield List<ApplicationModel>.from(_store.applications);
    }
  }

  @override
  Future<void> apply({
    required String requestId,
    required String ownerId,
    required String applicantId,
  }) async {
    _store.applyToRequest(
      requestId: requestId,
      ownerId: ownerId,
      applicantId: applicantId,
    );
  }

  @override
  Future<void> setStatus(String applicationId, String status) async {
    _store.setApplicationStatus(applicationId, status);
  }
}

class DemoMessageRepository implements MessageRepository {
  final _store = DemoStore.instance;

  @override
  Stream<List<MessageModel>> watchMessages(String requestId) async* {
    yield _store.messagesOf(requestId);
    await for (final _ in _store.changes) {
      yield _store.messagesOf(requestId);
    }
  }

  @override
  Future<void> sendMessage({
    required String requestId,
    required String senderId,
    required String text,
  }) async {
    _store.addMessage(requestId, senderId: senderId, text: text);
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