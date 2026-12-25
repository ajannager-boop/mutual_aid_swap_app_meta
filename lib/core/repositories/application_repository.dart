import '../models/application_model.dart';

abstract class ApplicationRepository {
  /// Applications where [uid] is a party (applicant or listing owner).
  /// Scoped queries are required: Firestore rules only allow party reads,
  /// so an unscoped collection query would be denied outright.
  Stream<List<ApplicationModel>> watchApplications(String uid);
  Future<void> apply({
    required String requestId,
    required String ownerId,
    required String applicantId,
  });
  Future<void> setStatus(String applicationId, String status);
}