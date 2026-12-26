import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/application_model.dart';
import 'application_repository.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Stream<List<ApplicationModel>> watchApplications(String uid) {
    if (uid.isEmpty) return Stream.value(const []);
    // Two party-scoped queries merged client-side; rules deny unscoped
    // reads, and Firestore has no OR across fields in one query here.
    final controller = StreamController<List<ApplicationModel>>();
    final byId = <String, ApplicationModel>{};
    final subs = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];

    void emit() {
      final list = byId.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (!controller.isClosed) controller.add(list);
    }

    for (final field in ['applicantId', 'ownerId']) {
      subs.add(
        _db
            .collection('applications')
            .where(field, isEqualTo: uid)
            .orderBy('createdAt', descending: true)
            .limit(200)
            .snapshots()
            .listen(
          (snap) {
            for (final d in snap.docs) {
              byId[d.id] = ApplicationModel.fromJson(d.data(), id: d.id);
            }
            // Drop docs this query no longer returns (deleted/changed).
            final ids = snap.docs.map((d) => d.id).toSet();
            byId.removeWhere((id, app) =>
                (field == 'applicantId'
                    ? app.applicantId == uid
                    : app.ownerId == uid) &&
                !ids.contains(id) &&
                app.applicantId != app.ownerId);
            emit();
          },
          onError: controller.addError,
        ),
      );
    }
    controller.onCancel = () async {
      for (final s in subs) {
        await s.cancel();
      }
    };
    return controller.stream;
  }

  @override
  Future<void> apply({
    required String requestId,
    required String ownerId,
    required String applicantId,
    bool waitlist = false,
    String intro = '',
  }) async {
    // Deterministic id (also enforced by Firestore rules) prevents
    // duplicate applications for the same listing + applicant.
    final doc = _db.collection('applications').doc('${requestId}_$applicantId');
    final existing = await doc.get();
    if (existing.exists) {
      // Re-apply after withdraw/reject/not-selected reopens the
      // same deterministic application instead of duplicating it.
      final status = (existing.data()?['status'] ?? '').toString();
      if (status == 'withdrawn' ||
          status == 'rejected' ||
          status == 'not_selected') {
        await doc.update({
          'status': waitlist ? 'waitlisted' : 'pending',
          'intro': intro.trim(),
        });
      }
      return;
    }
    final application = ApplicationModel(
      id: doc.id,
      requestId: requestId,
      ownerId: ownerId,
      applicantId: applicantId,
      status: waitlist ? 'waitlisted' : 'pending',
      intro: intro.trim(),
    );
    await doc.set(application.toJson()..remove('id'));
  }

  @override
  Future<void> setStatus(String applicationId, String status) async {
    final ref = _db.collection('applications').doc(applicationId);
    await ref.update({'status': status});
    if (status == 'active') {
      // Keep the accepted applicant in participants so they may mark
      // the listing completed; chat itself is gated by the application.
      final snap = await ref.get();
      final data = snap.data();
      if (data != null) {
        await _db.collection('requests').doc(data['requestId'] as String).update({
          'participants': FieldValue.arrayUnion([data['applicantId']]),
        });
      }
    }
    if (status == 'removed' || status == 'rejected' || status == 'withdrawn') {
      final snap = await ref.get();
      final data = snap.data();
      if (data != null) {
        await _db.collection('requests').doc(data['requestId'] as String).update({
          'participants': FieldValue.arrayRemove([data['applicantId']]),
        });
      }
    }
  }

  @override
  Future<void> setRsvp(String applicationId, String rsvp) async {
    await _db.collection('applications').doc(applicationId).update({'rsvp': rsvp});
  }
}