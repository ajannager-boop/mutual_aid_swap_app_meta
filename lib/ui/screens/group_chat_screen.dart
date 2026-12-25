import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/demo/demo_store.dart';
import '../../core/models/application_model.dart';
import '../../core/models/message_model.dart';
import '../../core/models/request_model.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/translatable_text.dart';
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
              stream: ref
                  .read(messageRepositoryProvider)
                  .watchGroupMessages(req.id),
              builder: (context, snap) {
                final list = snap.data ?? const <MessageModel>[];
                if (list.isEmpty) {
                  return Center(
                    child: Text(l10n.groupActivityHint,
                        style: TextStyle(color: muted)),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (ctx, i) {
                    final m = list[i];
                    final mine = m.senderId == _uid;
                    return Align(
                      alignment:
                          mine ? Alignment.centerRight : Alignment.centerLeft,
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
                              Text(m.text,
                                  style: TextStyle(
                                      color: mine ? Colors.white : text,
                                      fontSize: 14,
                                      height: 1.4))
                            else
                              TranslatableText(
                                original: m.text,
                                style: TextStyle(
                                    color: text, fontSize: 14, height: 1.4),
                                mutedColor: muted,
                              ),
                            const SizedBox(height: 3),
                            Text(
                              '${m.createdAt.hour.toString().padLeft(2, '0')}:${m.createdAt.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: mine ? Colors.white70 : muted),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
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
                  FilledButton(
                    onPressed: _send,
                    style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(14),
                    ),
                    child: const Icon(Icons.send_rounded, size: 20),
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
