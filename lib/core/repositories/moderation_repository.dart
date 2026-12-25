import 'package:cloud_firestore/cloud_firestore.dart';

import '../demo/demo_store.dart';

/// One filed report (moderation view).
class ReportEntry {
  final String id;
  final String listingId;
  final String ownerId;
  final String reporterId;
  final String reason;
  final String status; // open | reviewed | dismissed
  final DateTime? createdAt;

  const ReportEntry({
    required this.id,
    required this.listingId,
    required this.ownerId,
    required this.reporterId,
    required this.reason,
    required this.status,
    this.createdAt,
  });
}

/// Moderation: report queue, listing removal, bans.
///
/// Real mode is gated by Firestore rules: only uids with an
/// `admins/{uid}` doc (created in the Firebase console) can read
/// reports, delete other people's listings or write `banned/{uid}`.
/// Demo mode mirrors everything locally with seeded reports so the
/// screen is explorable without a second account.
class ModerationRepository {
  final bool _demo;
  ModerationRepository({bool? demo}) : _demo = demo ?? DemoStore.instance.demoMode;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<bool> isAdmin(String uid) async {
    if (_demo) return true;
    if (uid.isEmpty) return false;
    try {
      final doc = await _db.collection('admins').doc(uid).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  Stream<List<ReportEntry>> watchReports() {
    if (_demo) {
      final store = DemoStore.instance;
      List<ReportEntry> current() => store.reports
          .map((r) => ReportEntry(
                id: (r['id'] ?? '').toString(),
                listingId: (r['listingId'] ?? '').toString(),
                ownerId: (r['ownerId'] ?? '').toString(),
                reporterId: (r['reporterId'] ?? '').toString(),
                reason: (r['reason'] ?? 'other').toString(),
                status: (r['status'] ?? 'open').toString(),
                createdAt: DateTime.tryParse((r['createdAt'] ?? '').toString()),
              ))
          .toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(0))
            .compareTo(a.createdAt ?? DateTime(0)));
      return Stream.multi((controller) {
        controller.add(current());
        final sub = store.changes.listen((_) => controller.add(current()));
        controller.onCancel = sub.cancel;
      });
    }
    return _db
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .limit(200)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = d.data();
              final ts = data['createdAt'];
              return ReportEntry(
                id: d.id,
                listingId: (data['listingId'] ?? '').toString(),
                ownerId: (data['ownerId'] ?? '').toString(),
                reporterId: (data['reporterId'] ?? '').toString(),
                reason: (data['reason'] ?? 'other').toString(),
                status: (data['status'] ?? 'open').toString(),
                createdAt: ts is Timestamp ? ts.toDate() : null,
              );
            }).toList());
  }

  Future<void> setReportStatus(String id, String status) async {
    if (_demo) {
      DemoStore.instance.updateReportStatus(id, status);
      return;
    }
    await _db.collection('reports').doc(id).update({
      'status': status,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Removes a listing and its photo doc (moderation action).
  Future<void> deleteListing(String listingId) async {
    if (_demo) {
      DemoStore.instance.deleteRequest(listingId);
      return;
    }
    try {
      await _db.collection('listingPhotos').doc(listingId).delete();
    } catch (_) {}
    await _db.collection('requests').doc(listingId).delete();
  }

  Future<bool> isBanned(String uid) async {
    if (_demo) return DemoStore.instance.isBannedUser(uid);
    try {
      final doc = await _db.collection('banned').doc(uid).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  Future<void> banUser(String uid, String name) async {
    if (_demo) {
      DemoStore.instance.banUser(uid, name);
      return;
    }
    await _db.collection('banned').doc(uid).set({
      'name': name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unbanUser(String uid) async {
    if (_demo) {
      DemoStore.instance.unbanUser(uid);
      return;
    }
    await _db.collection('banned').doc(uid).delete();
  }
}
