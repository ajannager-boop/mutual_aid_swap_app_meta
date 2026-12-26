import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reward_model.dart';
import 'rating_repository.dart';

class RatingRepositoryImpl implements RatingRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Future<void> addRating({
    required String applicationId,
    required String requestId,
    required String fromUid,
    required String toUid,
    required int stars,
    String comment = '',
  }) async {
    final id = '${applicationId}_$fromUid';
    final rating = RewardModel(
      id: id,
      applicationId: applicationId,
      requestId: requestId,
      fromUid: fromUid,
      toUid: toUid,
      stars: stars.clamp(1, 5),
      comment: comment,
    );
    try {
      await _db.collection('ratings').doc(id).set(rating.toJson()..remove('id'));
    } on FirebaseException catch (e) {
      // Already rated (rules deny updates) — treat as done.
      if (e.code != 'permission-denied') rethrow;
    }
  }

  @override
  Future<bool> hasRated(String applicationId, String fromUid) async {
    try {
      final doc =
          await _db.collection('ratings').doc('${applicationId}_$fromUid').get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<List<RewardModel>> watchRatingsFor(String uid) {
    if (uid.isEmpty) return Stream.value(const []);
    return _db
        .collection('ratings')
        .where('toUid', isEqualTo: uid)
        .limit(200)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => RewardModel.fromJson(d.data(), id: d.id))
            .toList());
  }
}
