import 'package:cloud_firestore/cloud_firestore.dart';
import '../demo/demo_store.dart';

/// Report + block actions. Blocking is always mirrored into the local
/// DemoStore list so feed filtering works identically in demo and real
/// mode; in real mode the report/block also lands in Firestore, where
/// rules keep reports write-only for the reporter (moderation reads
/// them outside the app).
class SafetyRepository {
  final bool _demo;
  SafetyRepository({bool? demo}) : _demo = demo ?? DemoStore.instance.demoMode;

  Future<void> reportListing({
    required String listingId,
    required String ownerId,
    required String reporterId,
    required String reason,
  }) async {
    DemoStore.instance.addReport(
      listingId: listingId,
      ownerId: ownerId,
      reason: reason,
    );
    if (_demo) return;
    try {
      await FirebaseFirestore.instance.collection('reports').add({
        'listingId': listingId,
        'ownerId': ownerId,
        'reporterId': reporterId,
        'reason': reason,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Local copy already saved; a failed remote write must not
      // block the user from reporting.
    }
  }

  Future<void> blockUser({
    required String blockerId,
    required String blockedId,
    required String blockedName,
  }) async {
    DemoStore.instance.blockUser(blockedId, blockedName);
    if (_demo || blockerId.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(blockerId)
          .collection('blocks')
          .doc(blockedId)
          .set({
        'name': blockedName,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  /// Loads the signed-in user's Firestore block list into the local
  /// mirror, so feed filtering and the Settings subtitle are right
  /// after a fresh sign-in (previously only same-device blocks
  /// showed, and the subtitle wrongly said "no one blocked").
  Future<void> loadBlocks(String uid) async {
    if (_demo || uid.isEmpty) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('blocks')
          .get();
      for (final doc in snap.docs) {
        DemoStore.instance
            .blockUser(doc.id, (doc.data()['name'] ?? '').toString());
      }
    } catch (_) {}
  }

  Future<void> unblockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    DemoStore.instance.unblockUser(blockedId);
    if (_demo || blockerId.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(blockerId)
          .collection('blocks')
          .doc(blockedId)
          .delete();
    } catch (_) {}
  }
}
