// Pure chat presentation logic: timestamp grouping (day
// separators + time labels after a quiet gap) and URL
// extraction for linkified message text. Kept free of Flutter
// so it is unit-testable without a widget tree.

/// Quiet gap after which a fresh time label is shown above the
/// next message instead of repeating the time on every bubble.
const Duration kChatTimeLabelGap = Duration(minutes: 15);

enum ChatDayBucket { today, yesterday, other }

bool isSameChatDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

ChatDayBucket chatDayBucket(DateTime at, DateTime now) {
  if (isSameChatDay(at, now)) return ChatDayBucket.today;
  if (isSameChatDay(at, now.subtract(const Duration(days: 1)))) {
    return ChatDayBucket.yesterday;
  }
  return ChatDayBucket.other;
}

/// Separator rendered above a message, or null when the message
/// belongs to the current visual group.
class ChatSeparator {
  /// Non-null when a new day starts here (first message counts).
  final ChatDayBucket? day;

  /// Whether the separator carries the message time. True on a
  /// day change and after a gap longer than [kChatTimeLabelGap];
  /// a day separator without a time cannot happen.
  final bool showTime;

  final DateTime at;

  const ChatSeparator({required this.day, required this.showTime, required this.at});
}

/// One entry per message time, in order: the separator to show
/// above that message, or null for grouped follow-ups.
List<ChatSeparator?> chatSeparators(List<DateTime> times, DateTime now) {
  final result = <ChatSeparator?>[];
  DateTime? prev;
  for (final t in times) {
    if (prev == null || !isSameChatDay(prev, t)) {
      result.add(ChatSeparator(
          day: chatDayBucket(t, now), showTime: true, at: t));
    } else if (t.difference(prev) > kChatTimeLabelGap) {
      result.add(ChatSeparator(day: null, showTime: true, at: t));
    } else {
      result.add(null);
    }
    prev = t;
  }
  return result;
}

/// A run of message text; link runs carry the URL to copy/open.
class LinkSpan {
  final String text;
  final String? url;
  const LinkSpan(this.text, [this.url]);
  bool get isLink => url != null;
}

final RegExp _urlPattern = RegExp(
  r'(https?://[^\s]+|www\.[^\s]+)',
  caseSensitive: false,
);

const String _trailingPunctuation = '.,!?;:\u2026';

/// Splits [text] into plain and link spans. Trailing sentence
/// punctuation and unbalanced closing brackets stay plain text,
/// so "see https://example.org/a." links only the URL.
/// `www.` links gain an `https://` scheme in [LinkSpan.url]
/// while the visible text is left as written.
List<LinkSpan> extractLinks(String text) {
  final spans = <LinkSpan>[];
  var cursor = 0;
  for (final match in _urlPattern.allMatches(text)) {
    var end = match.end;
    var url = text.substring(match.start, end);
    // Trim trailing punctuation that belongs to the sentence.
    while (url.isNotEmpty &&
        _trailingPunctuation.contains(url[url.length - 1])) {
      url = url.substring(0, url.length - 1);
      end--;
    }
    // Trim closing brackets that have no opening partner inside
    // the URL, e.g. "(https://example.org/a)".
    for (final pair in const [('(', ')'), ('[', ']'), ('{', '}')]) {
      while (url.endsWith(pair.$2) &&
          pair.$2.allMatches(url).length >
              pair.$1.allMatches(url).length) {
        url = url.substring(0, url.length - 1);
        end--;
      }
    }
    // A bare scheme/host stub ("www." after trimming) is no link.
    final host = url.replaceFirst(
        RegExp(r'^https?://', caseSensitive: false), '');
    if (host.length < 4 || !host.contains('.')) continue;
    if (match.start > cursor) {
      spans.add(LinkSpan(text.substring(cursor, match.start)));
    }
    final normalized =
        url.toLowerCase().startsWith('www.') ? 'https://$url' : url;
    spans.add(LinkSpan(url, normalized));
    cursor = end;
  }
  if (cursor < text.length) spans.add(LinkSpan(text.substring(cursor)));
  if (spans.isEmpty) spans.add(LinkSpan(text));
  return spans;
}

bool containsLink(String text) => extractLinks(text).any((s) => s.isLink);
