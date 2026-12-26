import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/demo/demo_store.dart';
import '../../core/models/application_model.dart';
import '../../core/models/message_model.dart';
import '../../core/models/request_model.dart';
import '../../core/providers.dart';
import '../../core/connections_logic.dart';
import '../../core/rate_limiter.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/chat_format.dart';
import '../widgets/translatable_text.dart';
import '../widgets/chat_bits.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import 'request_detail_screen.dart';

/// Group-activity thread: organizer + accepted participants.
/// Exact meeting details are shared here by choice; the public
/// listing only ever shows the approximate area.
class GroupChatScreen extends ConsumerStatefulWidget {
  final RequestModel request;

  const GroupChatScreen({super.key, required this.request});

  @override
  ConsumerState<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends ConsumerState<GroupChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late RequestModel _req;
  List<ApplicationModel> _apps = const [];
  final Map<String, String> _names = {};
  final Set<String> _ratedApps = {};
  DateTime? _readMarkedThrough;
  late Stream<List<MessageModel>> _messages;

  Stream<List<MessageModel>> _watch() => ref
      .read(messageRepositoryProvider)
      .watchGroupMessages(widget.request.id, limit: kChatHistoryLimit);

  void _retry() => setState(() => _messages = _watch());

  /// See ChatScreen._markSeen: visible messages are read.
  void _markSeen(List<MessageModel> list) {
    DateTime? latest;
    for (final m in list) {
      if (m.senderId != _uid &&
          (latest == null || m.createdAt.isAfter(latest))) {
        latest = m.createdAt;
      }
    }
    if (latest == null) return;
    if (_readMarkedThrough != null &&
        !_readMarkedThrough!.isBefore(latest)) {
      return;
    }
    _readMarkedThrough = latest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(personalRepositoryProvider)
          .markRead(_uid, 'group_${_req.id}');
    });
  }

  StreamSubscription<List<RequestModel>>? _reqSub;
  StreamSubscription<List<ApplicationModel>>? _appSub;

  ApplicationModel? get _myApp {
    for (final a in _apps) {
      if (a.requestId == _req.id && a.applicantId == _uid) return a;
    }
    return null;
  }

  List<String> get _participants => _req.participants.isNotEmpty
      ? _req.participants
      : [_req.ownerId, if (_myApp?.status == 'active') _uid];

  @override
  void initState() {
    super.initState();
    _req = widget.request;
    _messages = _watch();
    ref
        .read(personalRepositoryProvider)
        .markRead(_uid, 'group_${_req.id}');
    _reqSub = ref.read(requestRepositoryProvider).watchRequests().listen((list) {
      for (final r in list) {
        if (r.id == _req.id && mounted) setState(() => _req = r);
      }
    }, onError: (_) {});
    _appSub = ref
        .read(applicationRepositoryProvider)
        .watchApplications(_uid)
        .listen((list) {
      if (mounted) setState(() => _apps = list);
      _loadRated(list);
    }, onError: (_) {});
  }

  Future<String> _nameOf(String uid) async {
    if (uid == _req.ownerId) return _req.ownerName;
    if (uid == _uid) return _myName;
    final cached = _names[uid];
    if (cached != null) return cached;
    var name = '';
    if (!DemoStore.instance.demoMode) {
      try {
        name = (await ref.read(userRepositoryProvider).getUser(uid))?.name ?? '';
      } catch (_) {}
    }
    if (name.isEmpty) {
      // Demo seed members have no user docs; sender names cover them.
      name = switch (uid) {
        'seed-demo-5' => 'Jonas B.',
        'seed-demo-group' => 'Elif D.',
        _ => uid.length > 8 ? uid.substring(0, 8) : uid,
      };
    }
    _names[uid] = name;
    return name;
  }

  Future<void> _removeParticipant(String uid, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.removeParticipant),
        content: Text(l10n.removeParticipantBody(name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.removeParticipant)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ApplicationModel? app;
    for (final a in _apps) {
      if (a.requestId == _req.id && a.applicantId == uid) app = a;
    }
    if (app != null) {
      await ref
          .read(applicationRepositoryProvider)
          .setStatus(app.id, 'removed');
    } else {
      await ref.read(requestRepositoryProvider).setParticipants(
          _req.id, _participants.where((p) => p != uid).toList());
    }
    await ref.read(notificationRepositoryProvider).notify(
          recipientId: uid,
          type: NotificationType.participantRemoved,
          actorId: _uid,
          actorName: _myName,
          listingId: _req.id,
          listingTitle: _req.title,
          applicationId: app?.id ?? '',
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.participantRemovedSnack)));
  }

  void _showMembers() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.members,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final uid in _participants)
                FutureBuilder<String>(
                  future: _nameOf(uid),
                  builder: (ctx, snap) {
                    final name = snap.data ?? '…';
                    ApplicationModel? app;
                    for (final a in _apps) {
                      if (a.requestId == _req.id && a.applicantId == uid) {
                        app = a;
                      }
                    }
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                          child: Text(name.isNotEmpty ? name[0] : '?')),
                      title: Text(name),
                      subtitle: Text(uid == _req.ownerId
                          ? l10n.organizer
                          : app?.rsvp == 'yes'
                              ? l10n.rsvpComing
                              : app?.rsvp == 'no'
                                  ? l10n.rsvpNotComing
                                  : ''),
                      trailing: (_uid == _req.ownerId && uid != _req.ownerId)
                          ? IconButton(
                              icon: const Icon(Icons.person_remove_rounded),
                              tooltip: l10n.removeParticipant,
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                _removeParticipant(uid, name);
                              },
                            )
                          : null,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  String get _uid => DemoStore.instance.demoMode
      ? DemoStore.demoUid
      : currentFirebaseUid();

  String get _myName => DemoStore.instance.demoMode
      ? DemoStore.instance.profileName
      : (currentFirebaseUser()?.displayName ?? '');

  @override
  void dispose() {
    _reqSub?.cancel();
    _appSub?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    // Organizer<->sender blocks are also enforced in rules; this
    // covers the organizer-blocked-me case in the UI.
    if (DemoStore.instance.isBlocked(_req.ownerId) && _uid != _req.ownerId) {
      return;
    }
    if (!await RateLimiter.tryAcquire('messages', kMessageLimit)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.rateLimitReached)));
      return;
    }
    _controller.clear();
    await ref.read(messageRepositoryProvider).sendGroupMessage(
          requestId: _req.id,
          senderId: _uid,
          senderName: _myName,
          text: text,
        );
    // In-app group message notice, at most one per member per day.
    final day = DateTime.now();
    final stamp =
        '${day.year}${day.month.toString().padLeft(2, '0')}${day.day.toString().padLeft(2, '0')}';
    for (final uid in _participants) {
      if (uid == _uid) continue;
      ref.read(notificationRepositoryProvider).notify(
            recipientId: uid,
            type: NotificationType.groupMessage,
            actorId: _uid,
            actorName: _myName,
            listingId: _req.id,
            listingTitle: _req.title,
            dedupeKey: 'gm_${_req.id}_${uid}_$stamp',
          );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _loadRated(List<ApplicationModel> apps) async {
    for (final app in apps) {
      if (app.requestId != _req.id || app.status != 'completed') continue;
      if (_ratedApps.contains(app.id)) continue;
      final rated =
          await ref.read(ratingRepositoryProvider).hasRated(app.id, _uid);
      if (rated && mounted) setState(() => _ratedApps.add(app.id));
    }
  }

  List<ApplicationModel> get _listingApps =>
      _apps.where((a) => a.requestId == _req.id).toList();

  bool get _isOrganizer => _uid == _req.ownerId;

  Future<void> _completeEvent() async {
    final l10n = AppLocalizations.of(context)!;
    final active =
        _listingApps.where((a) => a.status == 'active').toList();
    final names = <String, String>{};
    for (final app in active) {
      names[app.id] = await _nameOf(app.applicantId);
    }
    if (!mounted) return;
    final came = active.map((a) => a.id).toSet();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.whoCameTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.whoCameHint,
                  style: TextStyle(
                      fontSize: 12.5, color: AppColors.mutedOf(context))),
              const SizedBox(height: 8),
              for (final app in active)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(names[app.id] ?? ''),
                  value: came.contains(app.id),
                  onChanged: (v) => setDialogState(() {
                    if (v == true) {
                      came.add(app.id);
                    } else {
                      came.remove(app.id);
                    }
                  }),
                ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.commonCancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.completeEvent)),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final attended = <ApplicationModel>[];
    for (final app in active) {
      if (came.contains(app.id)) {
        attended.add(app);
        await ref
            .read(applicationRepositoryProvider)
            .setStatus(app.id, 'completed');
        ref.read(notificationRepositoryProvider).notify(
              recipientId: app.applicantId,
              type: NotificationType.eventCompleted,
              actorId: _uid,
              actorName: _myName,
              listingId: _req.id,
              listingTitle: _req.title,
              applicationId: app.id,
            );
      } else {
        // No-show: no rating either way.
        await ref
            .read(applicationRepositoryProvider)
            .setStatus(app.id, 'removed');
        ref.read(notificationRepositoryProvider).notify(
              recipientId: app.applicantId,
              type: NotificationType.participantRemoved,
              actorId: _uid,
              actorName: _myName,
              listingId: _req.id,
              listingTitle: _req.title,
              applicationId: app.id,
            );
      }
    }
    // Everyone not selected gets a kind closing note.
    for (final other in _listingApps.where((a) =>
        a.status == 'pending' ||
        a.status == 'chatting' ||
        a.status == 'waitlisted')) {
      await ref
          .read(applicationRepositoryProvider)
          .setStatus(other.id, 'not_selected');
      ref.read(notificationRepositoryProvider).notify(
            recipientId: other.applicantId,
            type: NotificationType.notSelected,
            actorId: _uid,
            actorName: _myName,
            listingId: _req.id,
            listingTitle: _req.title,
            applicationId: other.id,
          );
    }
    await ref.read(requestRepositoryProvider).setStatus(_req.id, 'closed');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.eventCompletedSnack)));
    _showRatingSheet(attended);
  }

  Future<void> _showRatingSheet(List<ApplicationModel> apps) async {
    final l10n = AppLocalizations.of(context)!;
    final targets = <(ApplicationModel, String, String)>[];
    for (final app in apps) {
      if (_ratedApps.contains(app.id)) continue;
      final toUid = _isOrganizer ? app.applicantId : _req.ownerId;
      targets.add((app, toUid, await _nameOf(toUid)));
    }
    if (!mounted || targets.isEmpty) return;
    final stars = <String, int>{};
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    _isOrganizer
                        ? l10n.rateParticipants
                        : l10n.rateOrganizer,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(l10n.tapStarsHint,
                    style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedOf(context))),
                const SizedBox(height: 12),
                for (final (app, _, name) in targets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                            child: Text(name.isNotEmpty ? name[0] : '?')),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700))),
                        for (var i = 1; i <= 5; i++)
                          IconButton(
                            tooltip: '$i/5',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              (stars[app.id] ?? 0) >= i
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: const Color(0xFFF9A825),
                            ),
                            onPressed: () =>
                                setSheetState(() => stars[app.id] = i),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: stars.isEmpty
                        ? null
                        : () async {
                            for (final (app, toUid, _) in targets) {
                              final value = stars[app.id] ?? 0;
                              if (value == 0) continue;
                              try {
                                await ref
                                    .read(ratingRepositoryProvider)
                                    .addRating(
                                      applicationId: app.id,
                                      requestId: _req.id,
                                      fromUid: _uid,
                                      toUid: toUid,
                                      stars: value,
                                    );
                              } catch (_) {
                                // Already rated: one rating per
                                // connection per rater, by design.
                              }
                              _ratedApps.add(app.id);
                            }
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                            if (!mounted) return;
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(l10n.ratingsSent)));
                          },
                    child: Text(l10n.submitRatings),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _eventActionBanner() {
    final l10n = AppLocalizations.of(context)!;
    final active = _listingApps.where((a) => a.status == 'active').length;
    final completed =
        _listingApps.where((a) => a.status == 'completed').toList();
    Widget? action;
    if (_isOrganizer && active > 0) {
      action = FilledButton.icon(
        onPressed: _completeEvent,
        icon: const Icon(Icons.celebration_rounded, size: 18),
        label: Text(l10n.completeEvent),
      );
    } else if (_isOrganizer &&
        completed.any((a) => !_ratedApps.contains(a.id))) {
      action = FilledButton.icon(
        onPressed: () => _showRatingSheet(completed),
        icon: const Icon(Icons.star_rounded, size: 18),
        label: Text(l10n.rateParticipants),
      );
    } else if (_myApp?.status == 'completed' &&
        !_ratedApps.contains(_myApp!.id)) {
      action = FilledButton.icon(
        onPressed: () => _showRatingSheet([_myApp!]),
        icon: const Icon(Icons.star_rounded, size: 18),
        label: Text(l10n.rateOrganizer),
      );
    }
    if (action == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SizedBox(width: double.infinity, child: action),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    final req = _req;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.groups_rounded),
            tooltip: l10n.members,
            onPressed: _showMembers,
          ),
        ],
        title: GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RequestDetailScreen(request: req),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(req.title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text(
                [
                  l10n.groupChat,
                  l10n.spotsUpTo(req.capacity),
                  if (req.eventAt != null)
                    DateFormat.MMMEd(
                            Localizations.localeOf(context).languageCode)
                        .add_Hm()
                        .format(req.eventAt!),
                ].join(' · '),
                style: TextStyle(fontSize: 11, color: muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: _messages,
              builder: (context, snap) {
                // Messages from people I blocked stay hidden.
                final list = (snap.data ?? const <MessageModel>[])
                    .where((m) =>
                        m.senderId == _uid ||
                        !DemoStore.instance.isBlocked(m.senderId))
                    .toList();
                _markSeen(list);
                if (snap.hasError && list.isEmpty) {
                  return ErrorState(onRetry: _retry);
                }
                if (list.isEmpty) {
                  return Center(
                    child: EmptyState(
                      icon: Icons.groups_rounded,
                      title: l10n.noMessagesYet,
                      hint: l10n.groupActivityHint,
                    ),
                  );
                }
                final separators = chatSeparators(
                    list.map((m) => m.createdAt).toList(), DateTime.now());
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (ctx, i) {
                    final m = list[i];
                    final mine = m.senderId == _uid;
                    final separator = separators[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (separator != null)
                          ChatSeparatorLabel(separator: separator),
                        Align(
                      alignment:
                          mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: GestureDetector(
                        onLongPress: () => copyChatText(context, m.text),
                        child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78),
                        decoration: BoxDecoration(
                          color: mine ? AppColors.primary : surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!mine && m.senderName.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(m.senderName,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary)),
                              ),
                            if (mine ||
                                !DemoStore.instance.translateMessages)
                              LinkifiedText(
                                text: m.text,
                                style: TextStyle(
                                    color: mine ? Colors.white : text,
                                    fontSize: 14,
                                    height: 1.4),
                                linkColor:
                                    mine ? Colors.white : AppColors.primary,
                              )
                            else
                              TranslatableText(
                                original: m.text,
                                style: TextStyle(
                                    color: text, fontSize: 14, height: 1.4),
                                mutedColor: muted,
                              ),
                          ],
                        ),
                        ),
                      ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          _eventActionBanner(),
          if (_myApp?.status == 'active' && req.eventAt != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Row(
                children: [
                  Icon(Icons.event_available_rounded, size: 18, color: muted),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(l10n.rsvpComing),
                    selected: _myApp!.rsvp == 'yes',
                    onSelected: (_) => ref
                        .read(applicationRepositoryProvider)
                        .setRsvp(_myApp!.id, 'yes'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(l10n.rsvpNotComing),
                    selected: _myApp!.rsvp == 'no',
                    onSelected: (_) => ref
                        .read(applicationRepositoryProvider)
                        .setRsvp(_myApp!.id, 'no'),
                  ),
                ],
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: l10n.writeMessageHint,
                        filled: true,
                        fillColor: surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: l10n.sendMessage,
                    child: FilledButton(
                    onPressed: _send,
                    style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(14),
                    ),
                    child: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
