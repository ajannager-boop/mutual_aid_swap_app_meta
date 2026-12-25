import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/application_model.dart';
import '../../core/models/request_model.dart';
import '../../core/constants.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/category_style.dart';
import 'chat_screen.dart';
import 'group_chat_screen.dart';
import 'request_form.dart';

class MyRequestsScreen extends ConsumerStatefulWidget {
  const MyRequestsScreen({super.key});
  @override
  ConsumerState<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends ConsumerState<MyRequestsScreen> {
  final List<RequestModel> _all = [];
  final List<ApplicationModel> _apps = [];
  String _kind = 'all'; // all | request | offer
  final Map<String, String> _names = {};
  String _bucket = 'active'; // active | expired | all
  late final StreamSubscription<List<RequestModel>> _reqSub;
  late final StreamSubscription<List<ApplicationModel>> _appSub;

  String get _uid {
    if (DemoStore.instance.demoMode) return DemoStore.demoUid;
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _reqSub = ref.read(requestRepositoryProvider).watchRequests().listen((list) {
      if (mounted) {
        setState(() {
          _all
            ..clear()
            ..addAll(list);
        });
      }
    });
    _appSub = ref.read(applicationRepositoryProvider).watchApplications(_uid).listen((list) {
      if (mounted) {
        setState(() {
          _apps
            ..clear()
            ..addAll(list);
        });
      }
    });
  }

  @override
  void dispose() {
    _reqSub.cancel();
    _appSub.cancel();
    super.dispose();
  }

  Future<void> _delete(RequestModel r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(ctx)!.deleteRequestTitle),
        content: Text(AppLocalizations.of(ctx)!.deleteRequestBody(r.title)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppLocalizations.of(ctx)!.commonGiveUp)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppLocalizations.of(ctx)!.commonDelete)),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(requestRepositoryProvider).deleteRequest(r.id);
  }

  Future<void> _close(RequestModel r) async {
    await ref.read(requestRepositoryProvider).setStatus(r.id, 'closed');
    // Pending/chatting/waitlisted people get a closing note and
    // their interest ends; selected (active) connections continue.
    for (final app in _apps.where((a) =>
        a.requestId == r.id &&
        (a.status == 'pending' ||
            a.status == 'chatting' ||
            a.status == 'waitlisted'))) {
      await ref
          .read(applicationRepositoryProvider)
          .setStatus(app.id, 'not_selected');
      await ref.read(notificationRepositoryProvider).notify(
            recipientId: app.applicantId,
            type: NotificationType.listingClosed,
            actorId: _uid,
            actorName: r.ownerName,
            listingId: r.id,
            listingTitle: r.title,
            applicationId: app.id,
          );
    }
  }

  Future<String> _nameOf(String uid) async {
    final cached = _names[uid];
    if (cached != null) return cached;
    var name = '';
    if (!DemoStore.instance.demoMode) {
      try {
        name = (await ref.read(userRepositoryProvider).getUser(uid))?.name ?? '';
      } catch (_) {}
    }
    if (name.isEmpty) {
      name = switch (uid) {
        'seed-demo-7' => 'Ayşe K.',
        'seed-demo-5' => 'Jonas B.',
        _ => uid.length > 8 ? uid.substring(0, 8) : uid,
      };
    }
    _names[uid] = name;
    return name;
  }

  /// Cancelling a group event closes the listing and notifies every
  /// accepted participant (in-app; no push backend).
  Future<void> _cancelEvent(RequestModel r) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cancelEvent),
        content: Text(l10n.cancelEventBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.cancelEvent)),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(requestRepositoryProvider).setStatus(r.id, 'closed');
    final recipients = <String>{
      ...r.participants,
      ..._apps
          .where((a) => a.requestId == r.id && a.status == 'active')
          .map((a) => a.applicantId),
    }..remove(_uid);
    for (final uid in recipients) {
      await ref.read(notificationRepositoryProvider).notify(
            recipientId: uid,
            type: NotificationType.eventCancelled,
            actorId: _uid,
            actorName: r.ownerName,
            listingId: r.id,
            listingTitle: r.title,
          );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.eventCancelledSnack)));
  }

  bool _isExpiredListing(RequestModel r) =>
      r.status == 'expired' || (r.isOpen && r.isExpired);

  /// Expired/closed listings are never deleted automatically; one tap
  /// republishes with a fresh lifetime for its kind.
  Future<void> _republish(RequestModel r) async {
    final now = DateTime.now();
    await ref.read(requestRepositoryProvider).updateRequest(r.copyWith(
          status: 'open',
          createdAt: now,
          expiresAt: now.add(Duration(days: defaultValidDaysFor(r.kind))),
        ));
    if (!mounted) return;
    setState(() => _bucket = 'active');
  }

  RequestModel? _listingOf(ApplicationModel a) =>
      _all.where((r) => r.id == a.requestId).firstOrNull;

  Future<void> _notifyApp(ApplicationModel a, String type) async {
    final listing = _listingOf(a);
    await ref.read(notificationRepositoryProvider).notify(
          recipientId: a.applicantId,
          type: type,
          actorId: a.ownerId,
          actorName: listing?.ownerName ?? '',
          listingId: a.requestId,
          listingTitle: listing?.title ?? '',
          applicationId: a.id,
        );
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  /// Owner starts a 1:1 chat with an interested person before
  /// selecting. Capped at 5 open chats per listing.
  Future<void> _startChat(ApplicationModel a) async {
    final l10n = AppLocalizations.of(context)!;
    final chatting = _apps
        .where((x) => x.requestId == a.requestId && x.status == 'chatting')
        .length;
    if (chatting >= 5) {
      _snack(l10n.chatLimitReached);
      return;
    }
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(a.id, 'chatting');
    await _notifyApp(a, NotificationType.chatStarted);
    final listing = _listingOf(a);
    if (!mounted || listing == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChatScreen(
          request: listing, application: a.copyWith(status: 'chatting')),
    ));
  }

  void _openAppChat(ApplicationModel a) {
    final listing = _listingOf(a);
    if (listing == null) return;
    if (listing.isGroup && a.status != 'chatting') {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => GroupChatScreen(request: listing)));
    } else {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ChatScreen(request: listing, application: a)));
    }
  }

  /// Selects an applicant into a spot. When the last spot fills,
  /// everyone still pending/chatting moves to the waitlist with a
  /// kind notification instead of silent ghosting.
  Future<void> _select(ApplicationModel a) async {
    final l10n = AppLocalizations.of(context)!;
    final listing = _listingOf(a);
    if (listing == null) return;
    final active = _apps
        .where((x) => x.requestId == listing.id && x.status == 'active')
        .length;
    if (active >= listing.capacity) {
      _snack(l10n.groupFull);
      return;
    }
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(a.id, 'active');
    await _notifyApp(a, NotificationType.applicationAccepted);
    if (active + 1 >= listing.capacity) {
      final others = _apps.where((x) =>
          x.requestId == listing.id &&
          x.id != a.id &&
          (x.status == 'pending' || x.status == 'chatting'));
      for (final other in others) {
        await ref
            .read(applicationRepositoryProvider)
            .setStatus(other.id, 'waitlisted');
        await _notifyApp(other, NotificationType.notSelected);
      }
      _snack(l10n.selectedSnack);
    } else {
      _snack(l10n.connectionAcceptedTitle);
    }
  }

  Future<void> _reject(ApplicationModel a) async {
    final l10n = AppLocalizations.of(context)!;
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(a.id, 'rejected');
    await _notifyApp(a, NotificationType.applicationRejected);
    _snack(l10n.connectionRejectedTitle);
  }

  /// Removing a selected person frees a spot: waitlisted people
  /// get a heads-up so the owner can pick from them.
  Future<void> _removeSelected(ApplicationModel a) async {
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(a.id, 'removed');
    await _notifyApp(a, NotificationType.participantRemoved);
    final waitlisted = _apps.where(
        (x) => x.requestId == a.requestId && x.status == 'waitlisted');
    for (final w in waitlisted) {
      await _notifyApp(w, NotificationType.spotOpened);
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'open':
        return AppLocalizations.of(context)!.statusOpen;
      case 'completed':
        return AppLocalizations.of(context)!.completed;
      case 'closed':
        return AppLocalizations.of(context)!.statusClosed;
      case 'expired':
        return AppLocalizations.of(context)!.expired;
      default:
        return s;
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'open':
        return AppColors.primary;
      case 'completed':
        return const Color(0xFF2E7D32);
      case 'closed':
        return const Color(0xFF6B7C82);
      case 'expired':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFFF57C00);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mineAll = _all.where((r) => r.ownerId == _uid).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final mine = mineAll.where((r) {
      final kindOk = _kind == 'all' || r.kind == _kind;
      final bucketOk = switch (_bucket) {
        'active' => r.isOpen && !r.isExpired,
        'expired' => _isExpiredListing(r) || r.status == 'closed',
        _ => true,
      };
      return kindOk && bucketOk;
    }).toList();
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.myRequests)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in [
                  ('active', AppLocalizations.of(context)!.activeTab),
                  ('expired', AppLocalizations.of(context)!.expired),
                  ('all', AppLocalizations.of(context)!.categoryAll),
                ])
                  ChoiceChip(
                    label: Text(o.$2),
                    selected: _bucket == o.$1,
                    onSelected: (_) => setState(() => _bucket = o.$1),
                  ),
                const SizedBox(width: 8),
                for (final o in [
                  ('all', AppLocalizations.of(context)!.categoryAll),
                  ('request', AppLocalizations.of(context)!.myRequestsTab),
                  ('offer', AppLocalizations.of(context)!.myOffersTab),
                ])
                  ChoiceChip(
                    label: Text(o.$2),
                    selected: _kind == o.$1,
                    onSelected: (_) => setState(() => _kind = o.$1),
                  ),
              ],
            ),
          ),
          Expanded(
            child: mine.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 56, color: muted),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.noRequestsYet,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)!.noRequestsYetHint,
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: mine.length,
              itemBuilder: (ctx, i) {
                final r = mine[i];
                final style = categoryStyle(r.offerCategory);
                final incoming = _apps
                    .where((a) => a.requestId == r.id && a.ownerId == _uid)
                    .toList();
                final effectiveStatus =
                    _isExpiredListing(r) ? 'expired' : r.status;
                final color = _statusColor(effectiveStatus);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: style.gradient),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(style.icon, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              r.title,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: text),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _statusLabel(effectiveStatus),
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        r.description,
                        style: TextStyle(fontSize: 13, color: muted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (r.isGroup) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.groups_rounded, size: 16, color: muted),
                            const SizedBox(width: 6),
                            Text(
                              '${AppLocalizations.of(context)!.participantsOf(
                                incoming
                                    .where((a) => a.status == 'active')
                                    .length,
                                r.capacity,
                              )} · ${AppLocalizations.of(context)!.comingCount(
                                incoming
                                    .where((a) =>
                                        a.status == 'active' &&
                                        a.rsvp == 'yes')
                                    .length,
                              )}',
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () =>
                                  Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => GroupChatScreen(request: r),
                              )),
                              icon: const Icon(Icons.forum_rounded, size: 16),
                              label: Text(
                                  AppLocalizations.of(context)!.groupChat),
                            ),
                          ],
                        ),
                      ],
                      if (incoming.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          AppLocalizations.of(context)!.incomingInterests(incoming.length),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: text),
                        ),
                        ...incoming.map((a) {
                          final l10n = AppLocalizations.of(context)!;
                          final statusText = switch (a.status) {
                            'pending' => l10n.statusPending,
                            'chatting' => l10n.statusChatting,
                            'waitlisted' => l10n.waitlisted,
                            'active' => l10n.statusActive,
                            'completed' => l10n.completed,
                            'not_selected' => l10n.statusNotSelected,
                            'rejected' => l10n.statusRejected,
                            'withdrawn' => l10n.statusWithdrawn,
                            'removed' => l10n.notifParticipantRemovedTitle,
                            _ => a.status,
                          };
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.person_rounded,
                                        size: 16, color: muted),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: FutureBuilder<String>(
                                        future: _nameOf(a.applicantId),
                                        builder: (ctx, snap) => Text(
                                          snap.data ?? '…',
                                          style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: text),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.softOf(context),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Text(statusText,
                                          style: TextStyle(
                                              fontSize: 11, color: muted)),
                                    ),
                                  ],
                                ),
                                if (a.intro.isNotEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 3, left: 22),
                                    child: Text(a.intro,
                                        style: TextStyle(
                                            fontSize: 12.5,
                                            color: muted,
                                            height: 1.35)),
                                  ),
                                Wrap(
                                  spacing: 4,
                                  children: [
                                    if (a.status == 'pending' ||
                                        a.status == 'waitlisted')
                                      TextButton.icon(
                                        onPressed: () => _startChat(a),
                                        icon: const Icon(
                                            Icons.chat_bubble_outline_rounded,
                                            size: 16),
                                        label: Text(l10n.startChat),
                                      ),
                                    if (a.status == 'chatting' ||
                                        a.status == 'active')
                                      TextButton.icon(
                                        onPressed: () => _openAppChat(a),
                                        icon: const Icon(
                                            Icons.chat_bubble_rounded,
                                            size: 16),
                                        label: Text(l10n.chat),
                                      ),
                                    if (a.status == 'pending' ||
                                        a.status == 'chatting' ||
                                        a.status == 'waitlisted')
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 44),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 18),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppRadius.pill)),
                                        ),
                                        onPressed: () => _select(a),
                                        child: Text(l10n.selectPerson),
                                      ),
                                    if (a.status == 'pending' ||
                                        a.status == 'chatting' ||
                                        a.status == 'waitlisted')
                                      TextButton(
                                        onPressed: () => _reject(a),
                                        child: Text(l10n.commonReject),
                                      ),
                                    if (a.status == 'active')
                                      TextButton(
                                        onPressed: () => _removeSelected(a),
                                        child: Text(l10n.removeSelected),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.end,
                        children: [
                          if (_isExpiredListing(r) ||
                              r.status == 'closed')
                            FilledButton.icon(
                              onPressed: () => _republish(r),
                              icon: const Icon(Icons.refresh_rounded,
                                  size: 16),
                              label: Text(
                                  AppLocalizations.of(context)!.republish),
                            ),
                          if (r.status == 'open' && !r.isExpired) ...[
                            if (r.isGroup)
                              TextButton.icon(
                                onPressed: () => _cancelEvent(r),
                                icon: const Icon(Icons.event_busy_rounded,
                                    size: 16),
                                label: Text(
                                    AppLocalizations.of(context)!.cancelEvent),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFC62828),
                                ),
                              ),
                            TextButton.icon(
                              onPressed: () => _close(r),
                              icon: const Icon(Icons.lock_outline_rounded, size: 16),
                              label: Text(AppLocalizations.of(context)!.commonClose),
                            ),
                            TextButton.icon(
                              onPressed: () => showDialog<bool>(
                                context: context,
                                builder: (_) => RequestFormDialog(existing: r),
                              ),
                              icon: const Icon(Icons.edit_rounded, size: 16),
                              label: Text(AppLocalizations.of(context)!.commonEdit),
                            ),
                          ],
                          TextButton.icon(
                            onPressed: () => _delete(r),
                            icon: const Icon(Icons.delete_outline_rounded, size: 16),
                            label: Text(AppLocalizations.of(context)!.commonDelete),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFC62828),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}