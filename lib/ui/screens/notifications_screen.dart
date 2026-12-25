import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/translation_service.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'my_requests_screen.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  final ValueChanged<String>? onOpenListing;
  final VoidCallback? onOpenConnections;

  const NotificationsScreen({
    super.key,
    this.onOpenListing,
    this.onOpenConnections,
  });

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _markedRead = false;
  final Map<String, String> _translatedTitles = {};
  final Set<String> _translating = {};

  /// Listing titles inside notification bodies are other people's
  /// text, so they translate like listing cards do (reader's
  /// language, original kept in storage).
  void _ensureTitlesTranslated(List<AppNotification> list) {
    if (!DemoStore.instance.translateMessages) return;
    final locale = Localizations.localeOf(context).languageCode;
    for (final n in list) {
      if (n.listingTitle.isEmpty || n.actorId == _uid) continue;
      if (_translatedTitles.containsKey(n.id) || !_translating.add(n.id)) {
        continue;
      }
      TranslationService.translateTo(_titleOf(n), locale).then((r) {
        if (r != null && mounted) {
          setState(() => _translatedTitles[n.id] = r.text);
        }
      });
    }
  }

  String _titleOf(AppNotification n) =>
      _translatedTitles[n.id] ?? n.listingTitle;

  String get _uid => DemoStore.instance.demoMode
      ? DemoStore.demoUid
      : currentFirebaseUid();

  String _time(DateTime d) {
    final l10n = AppLocalizations.of(context)!;
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return l10n.timeNow;
    if (diff.inMinutes < 60) return l10n.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.hoursAgo(diff.inHours);
    return l10n.daysAgo(diff.inDays);
  }

  ({String title, String body, IconData icon}) _render(AppNotification n) {
    final l10n = AppLocalizations.of(context)!;
    final actor = n.actorName.isNotEmpty ? n.actorName : l10n.userFallback;
    return switch (n.type) {
      NotificationType.applicationReceived => (
          title: l10n.notifApplicationReceivedTitle,
          body: l10n.notifApplicationReceivedBody(actor, _titleOf(n)),
          icon: Icons.favorite_rounded,
        ),
      NotificationType.applicationAccepted => (
          title: l10n.notifApplicationAcceptedTitle,
          body: l10n.notifApplicationAcceptedBody(_titleOf(n)),
          icon: Icons.handshake_rounded,
        ),
      NotificationType.applicationRejected => (
          title: l10n.notifApplicationRejectedTitle,
          body: l10n.notifApplicationRejectedBody(_titleOf(n)),
          icon: Icons.heart_broken_outlined,
        ),
      NotificationType.messageReceived => (
          title: l10n.notifMessageReceivedTitle,
          body: l10n.notifMessageReceivedBody(actor, _titleOf(n)),
          icon: Icons.chat_bubble_rounded,
        ),
      NotificationType.helpCompleted => (
          title: l10n.notifHelpCompletedTitle,
          body: l10n.notifHelpCompletedBody(actor, _titleOf(n), n.stars),
          icon: Icons.celebration_rounded,
        ),
      NotificationType.listingExpired => (
          title: l10n.notifListingExpiredTitle,
          body: l10n.notifListingExpiredBody(_titleOf(n)),
          icon: Icons.schedule_rounded,
        ),
      NotificationType.groupMessage => (
          title: l10n.notifGroupMessageTitle,
          body: l10n.notifGroupMessageBody(actor, _titleOf(n)),
          icon: Icons.groups_rounded,
        ),
      NotificationType.eventReminder => (
          title: l10n.notifEventReminderTitle,
          body: l10n.notifEventReminderBody(_titleOf(n)),
          icon: Icons.event_rounded,
        ),
      NotificationType.eventCancelled => (
          title: l10n.notifEventCancelledTitle,
          body: l10n.notifEventCancelledBody(_titleOf(n)),
          icon: Icons.event_busy_rounded,
        ),
      NotificationType.participantRemoved => (
          title: l10n.notifParticipantRemovedTitle,
          body: l10n.notifParticipantRemovedBody(_titleOf(n)),
          icon: Icons.person_remove_rounded,
        ),
      NotificationType.eventCompleted => (
          title: l10n.notifEventCompletedTitle,
          body: l10n.notifEventCompletedBody(_titleOf(n)),
          icon: Icons.celebration_rounded,
        ),
      NotificationType.chatStarted => (
          title: l10n.notifChatStartedTitle,
          body: l10n.notifChatStartedBody(_titleOf(n)),
          icon: Icons.chat_bubble_rounded,
        ),
      NotificationType.notSelected => (
          title: l10n.notifNotSelectedTitle,
          body: l10n.notifNotSelectedBody(_titleOf(n)),
          icon: Icons.hourglass_top_rounded,
        ),
      NotificationType.listingClosed => (
          title: l10n.notifListingClosedTitle,
          body: l10n.notifListingClosedBody(_titleOf(n)),
          icon: Icons.lock_outline_rounded,
        ),
      NotificationType.applicantWithdrawn => (
          title: l10n.notifApplicantWithdrawnTitle,
          body: l10n.notifApplicantWithdrawnBody(_titleOf(n)),
          icon: Icons.undo_rounded,
        ),
      NotificationType.listingRepublished => (
          title: l10n.notifListingRepublishedTitle,
          body: l10n.notifListingRepublishedBody(_titleOf(n)),
          icon: Icons.autorenew_rounded,
        ),
      NotificationType.spotOpened => (
          title: l10n.notifSpotOpenedTitle,
          body: l10n.notifSpotOpenedBody(_titleOf(n)),
          icon: Icons.event_available_rounded,
        ),
      _ => (
          title: n.title,
          body: n.body,
          icon: Icons.notifications_rounded,
        ),
    };
  }

  void _open(AppNotification n) {
    if (n.type == NotificationType.listingExpired ||
        n.type == NotificationType.listingRepublished) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const MyRequestsScreen()),
      );
      return;
    }
    // Connection events land on the Connections tab; a fresh interest
    // opens the listing so the owner can review applicants from there.
    if (n.type == NotificationType.applicationAccepted ||
        n.type == NotificationType.messageReceived ||
        n.type == NotificationType.groupMessage ||
        n.type == NotificationType.eventReminder ||
        n.type == NotificationType.helpCompleted ||
        n.type == NotificationType.eventCompleted ||
        n.type == NotificationType.chatStarted ||
        n.type == NotificationType.notSelected ||
        n.type == NotificationType.spotOpened ||
        n.type == NotificationType.listingClosed ||
        n.type == NotificationType.applicantWithdrawn) {
      Navigator.of(context).pop();
      widget.onOpenConnections?.call();
    } else if (n.listingId.isNotEmpty) {
      Navigator.of(context).pop();
      widget.onOpenListing?.call(n.listingId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.notifications)),
      body: StreamBuilder<List<AppNotification>>(
        stream:
            ref.read(notificationRepositoryProvider).watchNotifications(_uid),
        builder: (context, snap) {
          final list = snap.data ?? const <AppNotification>[];
          if (snap.hasData) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _ensureTitlesTranslated(list);
            });
          }
          if (snap.hasData && !_markedRead) {
            _markedRead = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(notificationRepositoryProvider).markAllRead(_uid);
            });
          }
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_none_rounded,
                      size: 56, color: muted),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.noNotifications,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)!.noNotificationsHint,
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final n = list[i];
              final rendered = _render(n);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _open(n),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            rendered.icon,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      rendered.title,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: text,
                                      ),
                                    ),
                                  ),
                                  if (!n.read)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE53935),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                rendered.body,
                                style: TextStyle(
                                    fontSize: 13, color: muted, height: 1.3),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _time(n.createdAt),
                                style: TextStyle(fontSize: 11, color: muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
