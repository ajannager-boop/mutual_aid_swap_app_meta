import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/chat_format.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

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
      ChatDayBucket.other =>
        DateFormat.yMMMd(locale).format(separator.at),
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
