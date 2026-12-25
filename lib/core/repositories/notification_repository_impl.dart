import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import 'notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _inbox(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) {
    if (uid.isEmpty) return Stream.value(const []);
    return _inbox(uid)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = Map<String, dynamic>.of(d.data());
              final ts = data['createdAt'];
              if (ts is Timestamp) data['createdAt'] = ts.toDate();
              return AppNotification.fromJson(data, id: d.id);
            }).toList());
  }

  @override
  Future<void> markAllRead(String uid) async {
    if (uid.isEmpty) return;
    try {
      final snap =
          await _inbox(uid).where('read', isEqualTo: false).limit(100).get();
      if (snap.docs.isEmpty) return;
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {'read': true});
      }
      await batch.commit();
    } catch (_) {
      // Best-effort; unread badge simply stays until next open.
    }
  }

  @override
  Future<void> notify({
    required String recipientId,
    required String type,
    required String actorId,
    String actorName = '',
    String listingId = '',
    String listingTitle = '',
    String applicationId = '',
    int stars = 0,
    String? dedupeKey,
  }) async {
    if (recipientId.isEmpty) return;
    // Self-notifications are blocked except the system-style
    // listing-expiry notice the owner generates for themselves.
    if (recipientId == actorId &&
        type != 'listing_expired' &&
        type != 'event_reminder') {
      return;
    }
    final data = <String, dynamic>{
      'type': type,
      'actorId': actorId,
      'actorName': actorName.length > 80 ? actorName.substring(0, 80) : actorName,
      'listingId': listingId,
      'listingTitle':
          listingTitle.length > 120 ? listingTitle.substring(0, 120) : listingTitle,
      'applicationId': applicationId,
      'stars': stars.clamp(0, 5),
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
    try {
      if (dedupeKey != null && dedupeKey.isNotEmpty) {
        // Deterministic id throttles repeats (e.g. one message
        // notification per thread per day); rules deny the update a
        // second write would become, and that denial is expected.
        await _inbox(recipientId).doc(dedupeKey).set(data);
      } else {
        await _inbox(recipientId).add(data);
      }
    } catch (_) {
      // Notification delivery must never fail the underlying action.
    }
  }
}
