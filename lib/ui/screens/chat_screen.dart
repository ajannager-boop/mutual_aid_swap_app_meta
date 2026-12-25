import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/application_model.dart';
import '../../core/models/message_model.dart';
import '../../core/models/request_model.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/translatable_text.dart';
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
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  String get _uid {
    if (DemoStore.instance.demoMode) return DemoStore.demoUid;
    return currentFirebaseUid();
  }

  // A pending application must be accepted by the listing owner
  // (My listings) before chat opens; opening chat never self-accepts.

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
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
    await ref
        .read(requestRepositoryProvider)
        .setStatus(widget.request.id, 'completed');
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

  String _timeLabel(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.surfaceOf(context);
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final isCompleted = widget.application.status == 'completed';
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
          if (!isCompleted)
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
              stream: ref
                  .read(messageRepositoryProvider)
                  .watchMessages(widget.application.id),
              builder: (context, snap) {
                final list = snap.data ?? const <MessageModel>[];
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      AppLocalizations.of(context)!.noMessagesYet,
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final m = list[i];
                    final mine = m.senderId == _uid;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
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
                          crossAxisAlignment: CrossAxisAlignment.end,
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
                              Text(
                                m.text,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.35,
                                  color: mine ? Colors.white : text,
                                ),
                              ),
                            const SizedBox(height: 2),
                            Text(
                              _timeLabel(m.createdAt),
                              style: TextStyle(
                                fontSize: 10,
                                color: mine ? Colors.white70 : muted,
                              ),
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
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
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
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: _send,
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

