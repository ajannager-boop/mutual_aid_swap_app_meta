import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/warning_model.dart';
import '../../core/status.dart';
import '../../core/providers.dart';
import '../../core/translation_service.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import 'chat_screen.dart';
import 'community_detail_screen.dart';
import 'group_chat_screen.dart';
import 'my_requests_screen.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  final ValueChanged<String>? onOpenListing;
  final void Function(String bucket)? onOpenConnections;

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
  late Stream<List<AppNotification>> _notifications;

  Stream<List<AppNotification>> _watch() =>
      ref.read(notificationRepositoryProvider).watchNotifications(_uid);

  void _retry() => setState(() => _notifications = _watch());

  @override
  void initState() {
    super.initState();
    _notifications = _watch();
  }

  final Map<String, String> _translatedTitles = {};

  /// Live actor names by uid: the actorName snapshot on a
  /// notification goes stale when that person renames, so the
  /// current profile name replaces it once resolved.
  final Map<String, String> _actorNames = {};
  final Set<String> _resolvingActors = {};

  void _ensureActorNames(List<AppNotification> list) {
    for (final n in list) {
      if (n.actorId.isEmpty ||
          _actorNames.containsKey(n.actorId) ||
          !_resolvingActors.add(n.actorId)) {
        continue;
      }
      ref.read(userRepositoryProvider).getDisplayName(n.actorId).then((name) {
        if (mounted && name.isNotEmpty) {
          setState(() => _actorNames[n.actorId] = name);
        }
      }).catchError((_) {});
    }
  }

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

  String get _uid =>
      DemoStore.instance.demoMode ? DemoStore.demoUid : currentFirebaseUid();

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
    final liveActor = _actorNames[n.actorId] ?? '';
    final actor = liveActor.isNotEmpty
        ? liveActor
        : (n.actorName.isNotEmpty ? n.actorName : l10n.userFallback);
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
          body: n.stars > 0
              ? l10n.notifHelpCompletedBody(actor, _titleOf(n), n.stars)
              : l10n.notifHelpCompletedNoStarsBody(actor, _titleOf(n)),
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
      NotificationType.eventNoShow => (
          title: l10n.notifEventNoShowTitle,
          body: l10n.notifEventNoShowBody(_titleOf(n)),
          icon: Icons.event_busy_rounded,
        ),
      NotificationType.spotOpened => (
          title: l10n.notifSpotOpenedTitle,
          body: l10n.notifSpotOpenedBody(_titleOf(n)),
          icon: Icons.event_available_rounded,
        ),
      NotificationType.adminWarning => (
          title: l10n.notifAdminWarningTitle,
          body: l10n.notifAdminWarningBody(
                  warningReasonLabel(l10n, n.warningReason)) +
              (n.warningNote.isEmpty ? '' : '\n\u201c${n.warningNote}\u201d'),
          icon: Icons.warning_amber_rounded,
        ),
      NotificationType.savedSearchMatch => (
          title: l10n.notifSavedSearchTitle,
          body: l10n.notifSavedSearchBody(_titleOf(n)),
          icon: Icons.bookmark_rounded,
        ),
      NotificationType.communityJoinRequest => (
          title: l10n.notifCommunityJoinRequestTitle,
          body: l10n.notifCommunityJoinRequestBody(actor, _titleOf(n)),
          icon: Icons.group_add_rounded,
        ),
      NotificationType.communityJoinApproved => (
          title: l10n.notifCommunityJoinApprovedTitle,
          body: l10n.notifCommunityJoinApprovedBody(_titleOf(n)),
          icon: Icons.groups_rounded,
        ),
      NotificationType.communityJoinRejected => (
          title: l10n.notifCommunityJoinRejectedTitle,
          body: l10n.notifCommunityJoinRejectedBody(_titleOf(n)),
          icon: Icons.group_off_rounded,
        ),
      NotificationType.communityListingRemoved => (
          title: l10n.notifCommunityListingRemovedTitle,
          body: l10n.notifCommunityListingRemovedBody(_titleOf(n)),
          icon: Icons.group_off_rounded,
        ),
      NotificationType.communityOwnershipTransferred => (
          title: l10n.notifCommunityOwnershipTransferredTitle,
          body: l10n.notifCommunityOwnershipTransferredBody(_titleOf(n)),
          icon: Icons.groups_rounded,
        ),
      NotificationType.communityOwnerChanged => (
          title: l10n.notifCommunityOwnerChangedTitle,
          body: l10n.notifCommunityOwnerChangedBody(_titleOf(n)),
          icon: Icons.groups_rounded,
        ),
      NotificationType.chatReopenRequest => (
          title: l10n.notifChatReopenRequestTitle,
          body: l10n.notifChatReopenRequestBody(actor, _titleOf(n)),
          icon: Icons.mark_chat_unread_outlined,
        ),
      NotificationType.chatReopenAccepted => (
          title: l10n.notifChatReopenAcceptedTitle,
          body: l10n.notifChatReopenAcceptedBody(actor, _titleOf(n)),
          icon: Icons.mark_chat_read_outlined,
        ),
      NotificationType.chatReopenDeclined => (
          title: l10n.notifChatReopenDeclinedTitle,
          body: l10n.notifChatReopenDeclinedBody(actor, _titleOf(n)),
          icon: Icons.chat_bubble_outline_rounded,
        ),
      _ => (
          // Legacy free-text rows can carry empty title/body;
          // never render a blank card.
          title: n.title.isNotEmpty ? n.title : l10n.notifications,
          body: n.body.isNotEmpty ? n.body : _titleOf(n),
          icon: Icons.notifications_rounded,
        ),
    };
  }

  Future<void> _open(AppNotification n) async {
    // Tapping marks exactly this notification read; merely opening
    // the inbox no longer clears everything.
    if (!n.read) {
      ref.read(notificationRepositoryProvider).markRead(_uid, n.id);
    }
    // Community join events: listingId is the community id, not a
    // listing; land on the community screen (approval queue for
    // leaders, membership state for the requester).
    if (n.type == NotificationType.communityJoinRequest ||
        n.type == NotificationType.communityJoinApproved ||
        n.type == NotificationType.communityJoinRejected ||
        n.type == NotificationType.communityListingRemoved ||
        n.type == NotificationType.communityOwnershipTransferred ||
        n.type == NotificationType.communityOwnerChanged) {
      if (n.listingId.isNotEmpty) {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CommunityDetailScreen(communityId: n.listingId),
        ));
      }
      return;
    }
    // Owner-action events land on My Listings, focused on the
    // listing's incoming-interest section — not the public detail.
    if (n.type == NotificationType.applicationReceived ||
        n.type == NotificationType.applicantWithdrawn ||
        n.type == NotificationType.listingExpired ||
        n.type == NotificationType.listingRepublished) {
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => MyRequestsScreen(
                focusListingId: n.listingId.isEmpty ? null : n.listingId)),
      );
      return;
    }
    // Exact-thread routing where the event identifies a connection:
    // resolve the application + listing and open that chat/group
    // directly instead of dropping the user on a bucket.
    const threadTypes = {
      NotificationType.messageReceived,
      NotificationType.chatStarted,
      NotificationType.applicationAccepted,
      NotificationType.helpCompleted,
      NotificationType.groupMessage,
      NotificationType.eventCompleted,
      NotificationType.chatReopenRequest,
      NotificationType.chatReopenAccepted,
      NotificationType.chatReopenDeclined,
    };
    if (threadTypes.contains(n.type) && n.listingId.isNotEmpty) {
      try {
        final listing =
            await ref.read(requestRepositoryProvider).getRequest(n.listingId);
        if (listing != null && mounted) {
          final apps = await ref
              .read(applicationRepositoryProvider)
              .watchApplications(_uid)
              .first;
          final app = apps
              .where((a) =>
                  a.id == n.applicationId ||
                  (n.applicationId.isEmpty &&
                      a.requestId == n.listingId &&
                      a.applicantId == _uid))
              .firstOrNull;
          if (!mounted) return;
          final groupThread = listing.isGroup &&
              !n.type.startsWith('chat_reopen') &&
              (n.type == NotificationType.groupMessage ||
                  n.type == NotificationType.eventCompleted ||
                  (app != null &&
                      (app.status == ApplicationStatus.active ||
                          app.status == 'completed')));
          if (groupThread) {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => GroupChatScreen(request: listing)));
            return;
          }
          if (app != null) {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    ChatScreen(request: listing, application: app)));
            return;
          }
        }
      } catch (_) {
        // Fall through to bucket routing below.
      }
      if (!mounted) return;
    }
    // Applicant/connection events land on the Connections tab.
    if (n.type == NotificationType.applicationAccepted ||
        n.type == NotificationType.applicationRejected ||
        n.type == NotificationType.messageReceived ||
        n.type == NotificationType.groupMessage ||
        n.type == NotificationType.eventCancelled ||
        n.type == NotificationType.participantRemoved ||
        n.type == NotificationType.eventNoShow ||
        n.type == NotificationType.helpCompleted ||
        n.type == NotificationType.eventCompleted ||
        n.type == NotificationType.chatStarted ||
        n.type == NotificationType.notSelected ||
        n.type == NotificationType.spotOpened ||
        n.type == NotificationType.listingClosed) {
      Navigator.of(context).pop();
      widget.onOpenConnections?.call(switch (n.type) {
        NotificationType.applicationRejected ||
        NotificationType.eventCancelled ||
        NotificationType.participantRemoved ||
        NotificationType.eventNoShow ||
        NotificationType.helpCompleted ||
        NotificationType.eventCompleted ||
        NotificationType.listingClosed =>
          'finished',
        NotificationType.notSelected ||
        NotificationType.spotOpened =>
          'waiting',
        _ => ApplicationStatus.active,
      });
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
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.notifications,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          // Icon, not a text button: "Alle als gelesen markieren"
          // overflowed the app bar by >100dp on narrow screens.
          IconButton(
            tooltip: AppLocalizations.of(context)!.markAllRead,
            icon: const Icon(Icons.done_all_rounded),
            onPressed: () =>
                ref.read(notificationRepositoryProvider).markAllRead(_uid),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)!.clearReadNotifications,
            icon: const Icon(Icons.cleaning_services_rounded),
            onPressed: () => ref
                .read(notificationRepositoryProvider)
                .clearReadNotifications(_uid),
          ),
        ],
      ),
      body: StreamBuilder<List<AppNotification>>(
        stream: _notifications,
        builder: (context, snap) {
          final list = snap.data ?? const <AppNotification>[];
          if (snap.hasData) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _ensureTitlesTranslated(list);
                _ensureActorNames(list);
              }
            });
          }
          if (snap.hasError && list.isEmpty) {
            return ErrorState(onRetry: _retry);
          }
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return Center(
                child: CircularProgressIndicator(
                    semanticsLabel:
                        AppLocalizations.of(context)!.commonLoading));
          }
          if (list.isEmpty) {
            return Center(
              child: EmptyState(
                icon: Icons.notifications_none_rounded,
                title: AppLocalizations.of(context)!.noNotifications,
                hint: AppLocalizations.of(context)!.noNotificationsHint,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final n = list[i];
              final rendered = _render(n);
              return Dismissible(
                key: ValueKey('notif-${n.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC62828),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(Icons.delete_rounded, color: Colors.white),
                ),
                onDismissed: (_) => ref
                    .read(notificationRepositoryProvider)
                    .deleteNotification(_uid, n.id),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () => _open(n),
                      onLongPress: () async {
                        final l10n = AppLocalizations.of(context)!;
                        final choice = await showModalBottomSheet<String>(
                          context: context,
                          builder: (ctx) => SafeArea(
                            child: ListTile(
                              leading: const Icon(Icons.delete_rounded,
                                  color: Color(0xFFC62828)),
                              title: Text(l10n.deleteNotification),
                              onTap: () => Navigator.pop(ctx, 'delete'),
                            ),
                          ),
                        );
                        if (choice == 'delete') {
                          await ref
                              .read(notificationRepositoryProvider)
                              .deleteNotification(_uid, n.id);
                        }
                      },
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
                                color: AppColors.primaryOf(context),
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
                                            color: AppColors.badgeRed,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    rendered.body,
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: muted,
                                        height: 1.3),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _time(n.createdAt),
                                    style:
                                        TextStyle(fontSize: 11, color: muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
