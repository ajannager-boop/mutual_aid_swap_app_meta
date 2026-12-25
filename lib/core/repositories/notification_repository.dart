import '../demo/demo_store.dart';
import 'notification_repository_impl.dart';

/// Recipient-scoped in-app notifications.
///
/// Events are written to the recipient (never as a self-notification to
/// the actor) and rendered from [NotificationType] + parameters in the
/// reader's language.
abstract class NotificationRepository {
  Stream<List<AppNotification>> watchNotifications(String uid);

  Future<void> markAllRead(String uid);

  /// Best-effort: failures are swallowed by implementations so a
  /// notification problem never blocks the underlying action.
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
  });

  factory NotificationRepository.create() => DemoStore.instance.demoMode
      ? DemoNotificationRepository()
      : NotificationRepositoryImpl();
}

class DemoNotificationRepository implements NotificationRepository {
  final _store = DemoStore.instance;

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) async* {
    yield List.of(_store.notifications);
    await for (final _ in _store.changes) {
      yield List.of(_store.notifications);
    }
  }

  @override
  Future<void> markAllRead(String uid) async {
    _store.markNotificationsRead();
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
    // Demo has one local user; events addressed to seed users have no
    // inbox to land in and are dropped rather than shown to the actor.
    if (recipientId != DemoStore.demoUid) return;
    _store.addTypedNotification(
      type: type,
      actorId: actorId,
      actorName: actorName,
      listingId: listingId,
      listingTitle: listingTitle,
      applicationId: applicationId,
      stars: stars,
      dedupeKey: dedupeKey,
    );
  }
}
