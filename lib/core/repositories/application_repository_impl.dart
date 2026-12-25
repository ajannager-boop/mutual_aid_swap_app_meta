import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/application_model.dart';
import 'application_repository.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Stream<List<ApplicationModel>> watchApplications() {
    return _db
        .collection('applications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ApplicationModel.fromJson(d.data(), id: d.id))
            .toList());
  }

  @override
  Future<void> apply({
    required String requestId,
    required String ownerId,
    required String applicantId,
  }) async {
    final existing = await _db
        .collection('applications')
        .where('requestId', isEqualTo: requestId)
        .where('applicantId', isEqualTo: applicantId)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return;
    final doc = _db.collection('applications').doc();
    final application = ApplicationModel(
      id: doc.id,
      requestId: requestId,
      ownerId: ownerId,
      applicantId: applicantId,
    );
    await doc.set(application.toJson()..remove('id'));
  }

  @override
  Future<void> setStatus(String applicationId, String status) async {
    final ref = _db.collection('applications').doc(applicationId);
    await ref.update({'status': status});
    if (status == 'active') {
      // Grant the accepted applicant chat access: Firestore rules gate
      // messages on the listing's participants array.
      final snap = await ref.get();
      final data = snap.data();
      if (data != null) {
        await _db.collection('requests').doc(data['requestId'] as String).update({
          'participants': FieldValue.arrayUnion([data['applicantId']]),
        });
      }
    }
  }
}