import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/application_model.dart';
import '../../core/models/message_model.dart';
import '../../core/models/request_model.dart';
import '../../core/providers.dart';
import '../../core/connections_logic.dart';
import '../../core/rate_limiter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/chat_format.dart';
import '../widgets/translatable_text.dart';
import '../widgets/chat_bits.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/safety_menu.dart';
import 'request_detail_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final RequestModel request;
  final ApplicationModel application;

  const ChatScreen({
    super.key,
    required this.request,
    required this.application,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  late String _status = widget.application.status;
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  DateTime? _readMarkedThrough;
  late Stream<List<MessageModel>> _messages;

  Stream<List<MessageModel>> _watch() => ref
      .read(messageRepositoryProvider)
      .watchMessages(widget.application.id, limit: kChatHistoryLimit);

  void _retry() => setState(() => _messages = _watch());

  /// Messages arriving while this screen is open are read by
  /// definition; advance readState so leaving does not resurrect
  /// an unread badge for messages already seen.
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
          .markRead(_uid, widget.application.id);
    });
  }

  String get _uid {
    if (DemoStore.instance.demoMode) return DemoStore.demoUid;
    return currentFirebaseUid();
  }

  bool get _isOwner => _uid == widget.application.ownerId;
  String get _otherUid => _isOwner
      ? widget.application.applicantId
      : widget.application.ownerId;
  bool get _otherBlocked => DemoStore.instance.isBlocked(_otherUid);
  bool get _canWrite =>
      !_otherBlocked &&
      (_status == 'chatting' || _status == 'active' || _status == 'completed');

  /// Owner selects this person from the chat. Filling the last
  /// spot moves everyone else to the waitlist with a notification.
  Future<void> _select() async {
    final l10n = AppLocalizations.of(context)!;
    final apps = await ref
        .read(applicationRepositoryProvider)
        .watchApplications(_uid)
        .first;
    final mine = apps.where((a) => a.requestId == widget.request.id);
    final active = mine.where((a) => a.status == 'active').length;
    if (active >= widget.request.capacity) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.groupFull)));
      return;
    }
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(widget.application.id, 'active');
    await ref.read(notificationRepositoryProvider).notify(
          recipientId: widget.application.applicantId,
          type: NotificationType.applicationAccepted,
          actorId: _uid,
          actorName: widget.request.ownerName,
          listingId: widget.request.id,
          listingTitle: widget.request.title,
          applicationId: widget.application.id,
        );
    if (active + 1 >= widget.request.capacity) {
      for (final other in mine.where((a) =>
          a.id != widget.application.id &&
          (a.status == 'pending' || a.status == 'chatting'))) {
        await ref
            .read(applicationRepositoryProvider)
            .setStatus(other.id, 'waitlisted');
        await ref.read(notificationRepositoryProvider).notify(
              recipientId: other.applicantId,
              type: NotificationType.notSelected,
              actorId: _uid,
              actorName: widget.request.ownerName,
              listingId: widget.request.id,
              listingTitle: widget.request.title,
              applicationId: other.id,
            );
      }
    }
    if (!mounted) return;
    setState(() => _status = 'active');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.selectedSnack)));
  }

  @override
  void initState() {
    super.initState();
    _messages = _watch();
    ref
        .read(personalRepositoryProvider)
        .markRead(_uid, widget.application.id);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || !_canWrite) return;
    if (!await RateLimiter.tryAcquire('messages', kMessageLimit)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.rateLimitReached)));
      return;
    }
    _controller.clear();
    await ref.read(messageRepositoryProvider).sendMessage(
          applicationId: widget.application.id,
          senderId: _uid,
          text: text,
        );
    final otherUid = _uid == widget.application.ownerId
        ? widget.application.applicantId
        : widget.application.ownerId;
    final now = DateTime.now();
    final day =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    await ref.read(notificationRepositoryProvider).notify(
          recipientId: otherUid,
          type: NotificationType.messageReceived,
          actorId: _uid,
          actorName: currentFirebaseUser()?.displayName ??
              DemoStore.instance.profileName,
          listingId: widget.request.id,
          listingTitle: widget.request.title,
          applicationId: widget.application.id,
          dedupeKey: 'msg_${widget.application.id}_${otherUid}_$day',
        );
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

  Future<void> _complete() async {
    final commentController = TextEditingController();
    final stars = await showDialog<int>(
      context: context,
      builder: (ctx) {
        var selected = 5;
        return StatefulBuilder(
          builder: (ctx, setSt) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(AppLocalizations.of(ctx)!.completeHelpTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(ctx)!.howWasExperience),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return IconButton(
                      tooltip: '${i + 1}/5',
                      icon: Icon(
                        i < selected ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: const Color(0xFFFFB300),
                        size: 30,
                      ),
                      onPressed: () => setSt(() => selected = i + 1),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentController,
                  maxLength: 300,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(ctx)!.ratingCommentHint,
                    counterText: '',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(ctx)!.commonCancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, selected), child: Text(AppLocalizations.of(ctx)!.commonComplete)),
            ],
          ),
        );
      },
    );
    if (stars == null || !mounted) return;
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(widget.application.id, 'completed');
    if (widget.request.capacity <= 1) {
      await ref
          .read(requestRepositoryProvider)
          .setStatus(widget.request.id, 'completed');
      // Everyone else gets a kind closing note, not silence.
      try {
        final apps = await ref
            .read(applicationRepositoryProvider)
            .watchApplications(_uid)
            .first;
        for (final other in apps.where((a) =>
            a.requestId == widget.request.id &&
            a.id != widget.application.id &&
            (a.status == 'pending' ||
                a.status == 'chatting' ||
                a.status == 'waitlisted'))) {
          await ref
              .read(applicationRepositoryProvider)
              .setStatus(other.id, 'not_selected');
          await ref.read(notificationRepositoryProvider).notify(
                recipientId: other.applicantId,
                type: NotificationType.notSelected,
                actorId: widget.application.ownerId,
                actorName: widget.request.ownerName,
                listingId: widget.request.id,
                listingTitle: widget.request.title,
                applicationId: other.id,
              );
        }
      } catch (_) {}
    }
    // Rate the other party, never yourself.
    final otherUid = _uid == widget.application.ownerId
        ? widget.application.applicantId
        : widget.application.ownerId;
    await ref.read(ratingRepositoryProvider).addRating(
          applicationId: widget.application.id,
          requestId: widget.request.id,
          fromUid: _uid,
          toUid: otherUid,
          stars: stars,
          comment: commentController.text.trim(),
        );
    await ref.read(notificationRepositoryProvider).notify(
          recipientId: otherUid,
          type: NotificationType.helpCompleted,
          actorId: _uid,
          actorName: currentFirebaseUser()?.displayName ??
              DemoStore.instance.profileName,
          listingId: widget.request.id,
          listingTitle: widget.request.title,
          applicationId: widget.application.id,
          stars: stars,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.connectionCompletedThanks)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.surfaceOf(context);
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final isCompleted = _status == 'completed';
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RequestDetailScreen(request: widget.request),
            ),
          ),
          child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.request.title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.open_in_new_rounded, size: 13),
              ],
            ),
            Text(
              isCompleted ? AppLocalizations.of(context)!.completed : AppLocalizations.of(context)!.online,
              style: TextStyle(
                fontSize: 11,
                color: isCompleted ? AppColors.primary : AppColors.primaryLight,
              ),
            ),
          ],
          ),
        ),
        actions: [
          if (_status == 'active')
            IconButton(
              tooltip: AppLocalizations.of(context)!.completeAndRateTooltip,
              onPressed: _complete,
              icon: const Icon(Icons.task_alt_rounded),
            ),
          SafetyMenu(
            listingId: widget.request.id,
            ownerId: _uid == widget.request.ownerId
                ? widget.application.applicantId
                : widget.request.ownerId,
            ownerName: _uid == widget.request.ownerId
                ? AppLocalizations.of(context)!.userFallback
                : widget.request.ownerName,
            reporterId: _uid,
            onBlocked: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: _messages,
              builder: (context, snap) {
                final list = snap.data ?? const <MessageModel>[];
                _markSeen(list);
                if (snap.hasError && list.isEmpty) {
                  return ErrorState(onRetry: _retry);
                }
                if (list.isEmpty) {
                  return Center(
                    child: EmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: AppLocalizations.of(context)!.noMessagesYet,
                    ),
                  );
                }
                final separators = chatSeparators(
                    list.map((m) => m.createdAt).toList(), DateTime.now());
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final m = list[i];
                    final mine = m.senderId == _uid;
                    final separator = separators[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (separator != null)
                          ChatSeparatorLabel(separator: separator),
                        Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: GestureDetector(
                        onLongPress: () => copyChatText(context, m.text),
                        child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: mine ? AppColors.primary : surface,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(mine ? 18 : 4),
                            bottomRight: Radius.circular(mine ? 4 : 18),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!mine &&
                                DemoStore.instance.translateMessages)
                              TranslatableText(
                                key: ValueKey('tr-${m.id}'),
                                original: m.text,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.35,
                                  color: text,
                                ),
                                mutedColor: muted,
                              )
                            else
                              LinkifiedText(
                                text: m.text,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.35,
                                  color: mine ? Colors.white : text,
                                ),
                                linkColor:
                                    mine ? Colors.white : AppColors.primary,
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
          if (_isOwner && _status == 'chatting')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _select,
                  icon: const Icon(Icons.handshake_rounded, size: 18),
                  label: Text(AppLocalizations.of(context)!.selectPerson),
                ),
              ),
            ),
          if (!_canWrite)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                  _otherBlocked
                      ? AppLocalizations.of(context)!.blockedChatNote
                      : AppLocalizations.of(context)!.chatClosedNote,
                  style: TextStyle(fontSize: 12.5, color: muted)),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      enabled: _canWrite,
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.writeMessageHint,
                        hintStyle: TextStyle(color: muted),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      tooltip: AppLocalizations.of(context)!.sendMessage,
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: _canWrite ? _send : null,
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

