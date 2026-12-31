import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/chat_file.dart';
import '../../core/chat_file_bridge.dart';
import '../../core/chat_format.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/message_model.dart';
import '../../l10n/app_localizations.dart';
import 'safety_menu.dart';

String chatTimeLabel(DateTime at) =>
    '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';

/// Centered separator above a message group: a day pill
/// ("Today · 14:32", "Yesterday · 21:04", "25 Dec 2026 · 09:15")
/// or, within one day after a quiet gap, just the time.
class ChatSeparatorLabel extends StatelessWidget {
  final ChatSeparator separator;
  const ChatSeparatorLabel({super.key, required this.separator});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final day = switch (separator.day) {
      ChatDayBucket.today => l10n.chatToday,
      ChatDayBucket.yesterday => l10n.chatYesterday,
      ChatDayBucket.other => DateFormat.yMMMd(locale).format(separator.at),
      null => null,
    };
    final time = separator.showTime ? chatTimeLabel(separator.at) : null;
    final label = [day, time].whereType<String>().join(' · ');
    if (day == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: Center(
          child: Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedOf(context))),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.softOf(context),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedOf(context))),
        ),
      ),
    );
  }
}

/// Copies [text] and confirms with a snackbar. Shared by the
/// long-press-to-copy message gesture and link taps.
Future<void> copyChatText(BuildContext context, String text,
    {bool isLink = false}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(isLink ? l10n.linkCopied : l10n.messageCopied),
    duration: const Duration(seconds: 2),
  ));
}

/// Message text with tappable URLs. There is no url_launcher
/// dependency (and none is added for this), so tapping a link
/// copies it with a confirmation instead of opening a browser.
class LinkifiedText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Color linkColor;
  final int? maxLines;

  const LinkifiedText({
    super.key,
    required this.text,
    required this.style,
    required this.linkColor,
    this.maxLines,
  });

  @override
  State<LinkifiedText> createState() => _LinkifiedTextState();
}

class _LinkifiedTextState extends State<LinkifiedText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final spans = extractLinks(widget.text).map((span) {
      if (!span.isLink) return TextSpan(text: span.text);
      final recognizer = TapGestureRecognizer()
        ..onTap = () => copyChatText(context, span.url!, isLink: true);
      _recognizers.add(recognizer);
      return TextSpan(
        text: span.text,
        style: TextStyle(
          color: widget.linkColor,
          decoration: TextDecoration.underline,
          decorationColor: widget.linkColor,
          fontWeight: FontWeight.w600,
        ),
        recognizer: recognizer,
      );
    }).toList();
    return Text.rich(
      TextSpan(children: spans),
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// Picks + recompresses a chat photo (max 1200px, JPEG q72,
/// <=300 KB — same no-Storage pattern as listing photos; EXIF is
/// stripped by recompression). Returns null when cancelled/too big.
Future<Uint8List?> pickChatPhoto(BuildContext context) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1200,
    maxHeight: 1200,
    imageQuality: 72,
  );
  if (picked == null) return null;
  final bytes = await picked.readAsBytes();
  if (bytes.length > 300000) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.photoTooLarge)));
    }
    return null;
  }
  return bytes;
}

/// Photo inside a chat bubble: lazy thumbnail, tap = fullscreen
/// with pinch zoom. The fetch future is created once in state,
/// not on every build.
class ChatPhotoBubble extends ConsumerStatefulWidget {
  final String messageId;
  const ChatPhotoBubble({super.key, required this.messageId});

  @override
  ConsumerState<ChatPhotoBubble> createState() => _ChatPhotoBubbleState();
}

class _ChatPhotoBubbleState extends ConsumerState<ChatPhotoBubble> {
  late final Future<Uint8List?> _future =
      ref.read(messageRepositoryProvider).getChatPhoto(widget.messageId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        final bytes = snap.data;
        if (bytes == null) {
          return SizedBox(
            width: 220,
            height: 150,
            child: Center(
                child: CircularProgressIndicator(
                    semanticsLabel:
                        AppLocalizations.of(context)!.commonLoading)),
          );
        }
        return Semantics(
          button: true,
          label: AppLocalizations.of(context)!.chatPhotoLabel,
          child: GestureDetector(
            onTap: () => showDialog<void>(
              context: context,
              builder: (ctx) => Dialog.fullscreen(
                backgroundColor: Colors.black,
                child: Stack(
                  children: [
                    Center(
                      child: InteractiveViewer(
                        child: Image.memory(bytes, fit: BoxFit.contain),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: IconButton(
                        tooltip: AppLocalizations.of(ctx)!.commonClose,
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                bytes,
                width: 220,
                height: 170,
                fit: BoxFit.cover,
                cacheWidth: 440,
                semanticLabel: AppLocalizations.of(context)!.chatPhotoLabel,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Picks a small chat file (<=700 KB, allowlisted types) via the
/// platform bridge. Returns null on cancel; explains oversize /
/// disallowed type / unsupported platform with a snackbar.
Future<PickedChatFile?> pickChatFileWithFeedback(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    return await pickChatFile();
  } on ChatFileProblem catch (problem) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(problem == ChatFileProblem.tooLarge
              ? l10n.fileTooLarge
              : l10n.fileTypeNotAllowed)));
    }
    return null;
  } on PlatformException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.code == 'too_large'
              ? l10n.fileTooLarge
              : l10n.fileOpenFailed)));
    }
    return null;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.fileOpenFailed)));
    }
    return null;
  }
}

IconData chatFileIcon(String name) {
  return switch (chatFileExtension(name)) {
    'pdf' => Icons.picture_as_pdf_rounded,
    'png' || 'jpg' || 'jpeg' || 'webp' => Icons.image_rounded,
    'mp3' || 'm4a' || 'ogg' || 'wav' => Icons.audio_file_rounded,
    'zip' => Icons.folder_zip_rounded,
    'xls' || 'xlsx' || 'csv' || 'ods' => Icons.table_chart_rounded,
    'ppt' || 'pptx' || 'odp' => Icons.slideshow_rounded,
    _ => Icons.description_rounded,
  };
}

/// File inside a chat bubble: icon, name, size; tap fetches the
/// bytes and opens/downloads them (web download, Android viewer
/// with share-sheet fallback).
class ChatFileBubble extends ConsumerStatefulWidget {
  final MessageModel message;
  final bool mine;
  const ChatFileBubble({super.key, required this.message, required this.mine});

  @override
  ConsumerState<ChatFileBubble> createState() => _ChatFileBubbleState();
}

class _ChatFileBubbleState extends ConsumerState<ChatFileBubble> {
  bool _busy = false;

  Future<void> _open() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final file = await ref
          .read(messageRepositoryProvider)
          .getChatFile(widget.message.id);
      if (file == null) throw StateError('missing file');
      await openChatFile(file);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.fileOpenFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = widget.message;
    final fg = widget.mine ? Colors.white : AppColors.textOf(context);
    final sub = widget.mine
        ? Colors.white.withOpacity(0.85)
        : AppColors.mutedOf(context);
    final size = formatChatFileSize(m.fileSize);
    return Semantics(
      button: true,
      label: '${m.fileName}, $size. ${l10n.fileDownloadHint}',
      child: InkWell(
        onTap: _open,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 180),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: widget.mine
                      ? Colors.white.withOpacity(0.18)
                      : AppColors.softOf(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _busy
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: fg),
                      )
                    : Icon(chatFileIcon(m.fileName), color: fg, size: 24),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(m.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: fg)),
                    const SizedBox(height: 2),
                    Text('$size · ${l10n.fileDownloadHint}',
                        style: TextStyle(fontSize: 11.5, color: sub)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Long-press actions for a chat bubble: copy (text messages) and
/// report (other people's messages/photos). The report names the
/// exact message id + thread so moderation can delete precisely
/// that message and its photo bytes.
Future<void> showMessageActions(
  BuildContext context, {
  required MessageModel message,
  required String listingId,
  required String reporterId,
  required String scope,
  required String scopeId,
  // Community chat extras: leader pin/unpin + moderation delete,
  // and blocking the sender without leaving the thread.
  bool canPin = false,
  bool canDelete = false,
  Future<void> Function()? onTogglePin,
  Future<void> Function()? onDeleteMessage,
  Future<void> Function()? onBlockSender,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final mine = message.senderId == reporterId;
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!message.isPhoto && !message.isFile)
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: Text(l10n.copyMessage),
              onTap: () => Navigator.pop(ctx, 'copy'),
            ),
          if (!mine)
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(l10n.report),
              onTap: () => Navigator.pop(ctx, 'report'),
            ),
          if (!mine && onBlockSender != null)
            ListTile(
              leading: const Icon(Icons.block_rounded),
              title: Text(l10n.blockUser),
              onTap: () => Navigator.pop(ctx, 'block'),
            ),
          if (canPin && onTogglePin != null)
            ListTile(
              leading: Icon(message.pinned
                  ? Icons.push_pin_outlined
                  : Icons.push_pin_rounded),
              title: Text(message.pinned ? l10n.unpinMessage : l10n.pinMessage),
              onTap: () => Navigator.pop(ctx, 'pin'),
            ),
          if (canDelete && onDeleteMessage != null)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: Text(l10n.deleteMessage),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  Future<bool> confirm(String title, String body, String actionLabel) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(actionLabel)),
        ],
      ),
    );
    return ok == true;
  }

  if (action == 'copy') {
    await copyChatText(context, message.text);
  } else if (action == 'pin') {
    await onTogglePin?.call();
  } else if (action == 'delete') {
    // Destructive message actions always ask first.
    if (await confirm(
        l10n.deleteMessage, l10n.deleteMessageBody, l10n.commonDelete)) {
      await onDeleteMessage?.call();
    }
  } else if (action == 'block') {
    final name =
        message.senderName.isEmpty ? l10n.userFallback : message.senderName;
    if (await confirm(
        l10n.blockConfirmTitle(name), l10n.blockConfirmBody, l10n.blockUser)) {
      await onBlockSender?.call();
    }
  } else if (action == 'report') {
    await showReportDialog(
      context,
      listingId: listingId,
      ownerId: message.senderId,
      reporterId: reporterId,
      targetType: 'message',
      targetId: message.id,
      scope: scope,
      scopeId: scopeId,
      hasPhoto: message.isPhoto,
    );
  }
}
