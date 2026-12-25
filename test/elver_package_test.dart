import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/repositories/auth_repository.dart';
import 'package:mutual_aid_swap_app/core/connections_logic.dart';
import 'package:mutual_aid_swap_app/core/models/message_model.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';

MessageModel msg(String sender, DateTime at, [String text = 'hi']) =>
    MessageModel(
        id: '$sender-${at.millisecondsSinceEpoch}',
        senderId: sender,
        text: text,
        createdAt: at);

RequestModel listing({
  bool repeat = false,
  int repeatDays = 30,
  DateTime? expiresAt,
  DateTime? eventAt,
  String owner = 'me',
  String status = 'open',
}) =>
    RequestModel(
      id: 'r1',
      ownerId: owner,
      title: 't',
      description: 'd',
      offerCategory: 'food',
      kind: 'offer',
      status: status,
      expiresAt: expiresAt ?? DateTime(2026, 1, 1),
      eventAt: eventAt,
      capacity: 5,
      repeatWeekly: repeat,
      repeatDays: repeatDays,
    );

void main() {
  final now = DateTime(2026, 6, 1, 12);

  group('unread counting', () {
    final msgs = [
      msg('other', now.subtract(const Duration(hours: 2))),
      msg('me', now.subtract(const Duration(hours: 1))),
      msg('other', now.subtract(const Duration(minutes: 5))),
    ];
    test('never opened counts all incoming', () {
      expect(unreadCount(msgs, 'me', null), 2);
    });
    test('only newer than lastRead counts, own never counts', () {
      expect(
          unreadCount(
              msgs, 'me', now.subtract(const Duration(minutes: 30))),
          1);
      expect(unreadCount(msgs, 'me', now), 0);
    });
    test('last message + activity fallback', () {
      expect(lastMessageOf(msgs)?.createdAt,
          now.subtract(const Duration(minutes: 5)));
      expect(lastMessageOf(const []), isNull);
      final fb = now.subtract(const Duration(days: 3));
      expect(connectionActivity(const [], fb), fb);
      expect(connectionActivity(msgs, fb),
          now.subtract(const Duration(minutes: 5)));
    });
    test('relative buckets', () {
      expect(relativeBucket(now, now), ('now', 0));
      expect(
          relativeBucket(
              now.subtract(const Duration(minutes: 7)), now),
          ('minutes', 7));
      expect(relativeBucket(now.subtract(const Duration(hours: 3)), now),
          ('hours', 3));
      expect(relativeBucket(now.subtract(const Duration(days: 2)), now),
          ('days', 2));
    });
    test('thread keys', () {
      expect(appThreadKey('a1'), 'a1');
      expect(groupThreadKey('r1'), 'group_r1');
    });
  });

  group('favorites', () {
    test('toggle adds and removes', () {
      expect(toggleFavorite({}, 'r1', isOwn: false), {'r1'});
      expect(toggleFavorite({'r1', 'r2'}, 'r1', isOwn: false), {'r2'});
    });
    test('own listing cannot be favorited', () {
      expect(toggleFavorite({}, 'r1', isOwn: true), isEmpty);
    });
  });

  group('recurring listings', () {
    test('expired recurring own listing auto-republishes', () {
      expect(
          shouldAutoRepublish(
              listing(repeat: true), 'me', DateTime(2026, 1, 2)),
          isTrue);
    });
    test('non-recurring, foreign, closed or live listings do not', () {
      final after = DateTime(2026, 1, 2);
      expect(shouldAutoRepublish(listing(), 'me', after), isFalse);
      expect(
          shouldAutoRepublish(
              listing(repeat: true, owner: 'other'), 'me', after),
          isFalse);
      expect(
          shouldAutoRepublish(
              listing(repeat: true, status: 'closed'), 'me', after),
          isFalse);
      expect(
          shouldAutoRepublish(
              listing(repeat: true), 'me', DateTime(2025, 12, 31)),
          isFalse);
    });
    test('republished expiry reuses picked lifetime', () {
      expect(republishedExpiry(listing(repeatDays: 7), now),
          now.add(const Duration(days: 7)));
      expect(republishedExpiry(listing(repeatDays: 0), now),
          now.add(const Duration(days: 30)));
    });
    test('weekly event advances past now', () {
      final past = now.subtract(const Duration(days: 15));
      final next = nextWeeklyEvent(past, now)!;
      expect(next.isAfter(now), isTrue);
      expect(next.difference(past).inDays % 7, 0);
      expect(nextWeeklyEvent(null, now), isNull);
      final future = now.add(const Duration(days: 2));
      expect(nextWeeklyEvent(future, now), future);
    });
    test('model roundtrip keeps repeat fields', () {
      final r = listing(repeat: true, repeatDays: 90);
      final back = RequestModel.fromJson(r.toJson(), id: r.id);
      expect(back.repeatWeekly, isTrue);
      expect(back.repeatDays, 90);
    });
  });
  group('account deletion cleanup', () {
    test('erases favorites and readState subcollections', () {
      expect(accountDeletionSubcollections,
          containsAll(['private', 'blocks', 'notifications', 'favorites', 'readState']));
    });
  });
}
