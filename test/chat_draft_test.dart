import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/chat_format.dart';
import 'package:mutual_aid_swap_app/core/listing_draft.dart';

void main() {
  group('chat day buckets', () {
    final now = DateTime(2026, 12, 26, 2, 30);
    test('today / yesterday / other', () {
      expect(chatDayBucket(DateTime(2026, 12, 26, 0, 5), now),
          ChatDayBucket.today);
      expect(chatDayBucket(DateTime(2026, 12, 25, 23, 59), now),
          ChatDayBucket.yesterday);
      expect(chatDayBucket(DateTime(2026, 12, 24, 12), now),
          ChatDayBucket.other);
      expect(chatDayBucket(DateTime(2026, 12, 27, 1), now),
          ChatDayBucket.other);
    });

    test('yesterday across month and year boundaries', () {
      expect(
          chatDayBucket(
              DateTime(2026, 12, 31, 22), DateTime(2027, 1, 1, 1)),
          ChatDayBucket.yesterday);
      expect(
          chatDayBucket(
              DateTime(2026, 2, 28, 22), DateTime(2026, 3, 1, 1)),
          ChatDayBucket.yesterday);
    });
  });

  group('chat separators', () {
    final now = DateTime(2026, 12, 26, 18);
    test('first message gets a day separator with time', () {
      final seps = chatSeparators([DateTime(2026, 12, 26, 9, 15)], now);
      expect(seps.single!.day, ChatDayBucket.today);
      expect(seps.single!.showTime, isTrue);
    });

    test('close follow-ups are grouped, gap over 15 min labels time', () {
      final seps = chatSeparators([
        DateTime(2026, 12, 26, 9, 0),
        DateTime(2026, 12, 26, 9, 10),
        DateTime(2026, 12, 26, 9, 25), // exactly 15: still grouped
        DateTime(2026, 12, 26, 9, 41), // 16 min gap: label
        DateTime(2026, 12, 26, 9, 42),
      ], now);
      expect(seps[0]!.day, ChatDayBucket.today);
      expect(seps[1], isNull);
      expect(seps[2], isNull);
      expect(seps[3]!.day, isNull);
      expect(seps[3]!.showTime, isTrue);
      expect(seps[4], isNull);
    });

    test('day change always separates, even minutes apart', () {
      final seps = chatSeparators([
        DateTime(2026, 12, 25, 23, 58),
        DateTime(2026, 12, 26, 0, 3),
      ], now);
      expect(seps[0]!.day, ChatDayBucket.yesterday);
      expect(seps[1]!.day, ChatDayBucket.today);
      expect(seps[1]!.showTime, isTrue);
    });

    test('older days bucket as other', () {
      final seps = chatSeparators([
        DateTime(2026, 12, 20, 10),
        DateTime(2026, 12, 21, 10),
      ], now);
      expect(seps[0]!.day, ChatDayBucket.other);
      expect(seps[1]!.day, ChatDayBucket.other);
    });

    test('empty thread', () {
      expect(chatSeparators(const [], now), isEmpty);
    });
  });

  group('link extraction', () {
    test('no link stays one plain span', () {
      final spans = extractLinks('Cumartesi uygun mu?');
      expect(spans, hasLength(1));
      expect(spans.single.isLink, isFalse);
      expect(containsLink('Cumartesi uygun mu?'), isFalse);
    });

    test('https link inside text', () {
      final spans =
          extractLinks('bak: https://example.org/a-b doğru mu?');
      expect(spans.map((s) => s.text),
          ['bak: ', 'https://example.org/a-b', ' doğru mu?']);
      expect(spans[1].url, 'https://example.org/a-b');
    });

    test('trailing sentence punctuation is not part of the link', () {
      final spans = extractLinks('Şuna bak https://example.org/x.');
      expect(spans.last.text, '.');
      expect(spans[1].url, 'https://example.org/x');
    });

    test('unbalanced closing bracket trimmed, balanced kept', () {
      final wrapped = extractLinks('(https://example.org/a)');
      expect(wrapped.map((s) => s.text),
          ['(', 'https://example.org/a', ')']);
      final wiki = extractLinks('https://example.org/wiki/A_(b) ok');
      expect(wiki.first.url, 'https://example.org/wiki/A_(b)');
    });

    test('www link gains https scheme, text unchanged', () {
      final spans = extractLinks('www.example.org/sayfa adresi');
      expect(spans.first.text, 'www.example.org/sayfa');
      expect(spans.first.url, 'https://www.example.org/sayfa');
    });

    test('multiple links', () {
      final spans = extractLinks(
          'https://a.example.org ve www.b.example.org/x?y=1');
      expect(spans.where((s) => s.isLink), hasLength(2));
      expect(spans.last.url, 'https://www.b.example.org/x?y=1');
    });

    test('bare stubs are not links', () {
      expect(containsLink('www. yazdım'), isFalse);
      expect(containsLink('https://x'), isFalse);
    });
  });

  group('listing draft encode/decode', () {
    test('round trip keeps all fields', () {
      final draft = ListingDraft(
        title: 'Merdiven lazım',
        description: 'Olukları temizlemek için iki saatliğine',
        rewardNote: 'Ev yemeği',
        category: 'transport',
        subcategory: 'heavy_lifting',
        kind: 'offer',
        capacity: 6,
        validDays: 30,
        repeatWeekly: true,
        city: 'Eindhoven',
        countryCode: 'NL',
        latitude: 51.44,
        longitude: 5.47,
        eventAt: DateTime(2027, 1, 3, 10, 30),
      );
      final back = ListingDraft.decode(draft.encode())!;
      expect(back.title, draft.title);
      expect(back.description, draft.description);
      expect(back.rewardNote, draft.rewardNote);
      expect(back.category, draft.category);
      expect(back.subcategory, draft.subcategory);
      expect(back.kind, 'offer');
      expect(back.capacity, 6);
      expect(back.validDays, 30);
      expect(back.repeatWeekly, isTrue);
      expect(back.city, 'Eindhoven');
      expect(back.countryCode, 'NL');
      expect(back.latitude, 51.44);
      expect(back.longitude, 5.47);
      expect(back.eventAt, draft.eventAt);
    });

    test('empty or corrupt data decodes to null', () {
      expect(ListingDraft.decode(null), isNull);
      expect(ListingDraft.decode(''), isNull);
      expect(ListingDraft.decode('not json'), isNull);
      expect(ListingDraft.decode('[1,2]'), isNull);
      expect(ListingDraft.decode('{"title":"  ","description":""}'),
          isNull);
    });

    test('partial data gets safe defaults, capacity clamped', () {
      final back =
          ListingDraft.decode('{"title":"Hi","capacity":99,"kind":"x"}')!;
      expect(back.title, 'Hi');
      expect(back.capacity, 20);
      expect(back.kind, 'request');
      expect(back.validDays, 14);
      expect(back.eventAt, isNull);
    });

    test('isEmpty only cares about typed text', () {
      expect(const ListingDraft(category: 'food', kind: 'offer').isEmpty,
          isTrue);
      expect(const ListingDraft(rewardNote: 'çay').isEmpty, isFalse);
    });
  });

  group('listing validation minimums', () {
    test('title and description length, trimmed', () {
      expect(isListingTitleValid('ab'), isFalse);
      expect(isListingTitleValid('  abc  '), isTrue);
      expect(isListingDescriptionValid('kısa'), isFalse);
      expect(isListingDescriptionValid('yeterince uzun açıklama'), isTrue);
      expect(isListingDescriptionValid('          '), isFalse);
    });
  });
}
