import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/application_flow.dart';
import 'package:mutual_aid_swap_app/core/demo/demo_store.dart';
import 'package:mutual_aid_swap_app/core/models/application_model.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/core/rate_limiter.dart';
import 'package:mutual_aid_swap_app/core/repositories/moderation_repository.dart';

RequestModel listing({int capacity = 1, List<String> participants = const ['o']}) =>
    RequestModel(
      id: 'r1',
      ownerId: 'o',
      title: 't',
      description: 'd',
      offerCategory: 'food',
      locationLabel: 'Eindhoven',
      capacity: capacity,
      participants: participants,
      expiresAt: DateTime.now().add(const Duration(days: 7)),
    );

void main() {
  group('capacity / selection', () {
    test('capacity 1 fills with one accepted applicant', () {
      expect(listing(participants: ['o']).isFull, isFalse);
      expect(listing(participants: ['o', 'a']).isFull, isTrue);
    });
    test('general capacity counts accepted applicants only', () {
      final r = listing(capacity: 3, participants: ['o', 'a', 'b']);
      expect(r.acceptedCount, 2);
      expect(r.isFull, isFalse);
      expect(listing(capacity: 3, participants: ['o', 'a', 'b', 'c']).isFull,
          isTrue);
    });
    test('event date can be cleared via copyWith', () {
      final r = listing(capacity: 4)
          .copyWith(eventAt: DateTime(2026, 1, 10, 18));
      expect(r.eventAt, isNotNull);
      expect(r.copyWith(clearEventAt: true).eventAt, isNull);
      expect(r.copyWith().eventAt, r.eventAt);
    });
    test('legacy precise coordinates round on read', () {
      final r = RequestModel.fromJson({
        'id': 'x',
        'ownerId': 'o',
        'latitude': 51.441642,
        'longitude': 5.469722,
        'hasPhoto': true,
      });
      expect(r.latitude, 51.44);
      expect(r.longitude, 5.47);
      expect(r.hasPhoto, isTrue);
    });
  });

  group('application transitions', () {
    test('withdraw allowed from open interest and active only', () {
      for (final s in ['pending', 'chatting', 'waitlisted', 'active']) {
        expect(canWithdraw(s), isTrue, reason: s);
      }
      for (final s in ['completed', 'rejected', 'removed', 'withdrawn']) {
        expect(canWithdraw(s), isFalse, reason: s);
      }
    });
    test('reapply after withdraw/reject/not-selected', () {
      expect(canReapply('withdrawn'), isTrue);
      expect(canReapply('rejected'), isTrue);
      expect(canReapply('not_selected'), isTrue);
      expect(canReapply('active'), isFalse);
    });
    test('chat writable only chatting/active/completed', () {
      expect(isChatWritable('chatting'), isTrue);
      expect(isChatWritable('pending'), isFalse);
      expect(isChatWritable('withdrawn'), isFalse);
    });
    test('listing close ends open interest, not active', () {
      expect(endsOnListingClose('pending'), isTrue);
      expect(endsOnListingClose('waitlisted'), isTrue);
      expect(endsOnListingClose('active'), isFalse);
      expect(endsOnListingClose('completed'), isFalse);
    });
    test('application intro roundtrips', () {
      final a = ApplicationModel(
          id: 'r_a', requestId: 'r', ownerId: 'o', applicantId: 'a',
          status: 'withdrawn', intro: 'hello');
      final b = ApplicationModel.fromJson(a.toJson());
      expect(b.status, 'withdrawn');
      expect(b.intro, 'hello');
    });
  });

  group('rate limiter', () {
    test('window allows up to max then blocks', () {
      const limit = RateLimitWindow(3, Duration(hours: 1));
      final now = DateTime(2026, 1, 1, 12);
      final events = [now, now, now];
      expect(limit.allows(events.sublist(0, 2), now), isTrue);
      expect(limit.allows(events, now), isFalse);
    });
    test('old events fall out of the window', () {
      const limit = RateLimitWindow(1, Duration(days: 1));
      final now = DateTime(2026, 1, 3);
      final old = [DateTime(2026, 1, 1)];
      expect(limit.allows(old, now), isTrue);
      expect(limit.pruned(old, now), isEmpty);
    });
    test('configured limits are generous', () {
      expect(kListingLimit.maxEvents, greaterThanOrEqualTo(10));
      expect(kApplicationLimit.maxEvents, greaterThanOrEqualTo(30));
      expect(kMessageLimit.maxEvents, greaterThanOrEqualTo(100));
    });
  });

  group('moderation demo repository', () {
    test('demo admin, ban and unban mirror locally', () async {
      final repo = ModerationRepository(demo: true);
      expect(await repo.isAdmin('anyone'), isTrue);
      await repo.banUser('bad-actor', 'Bad');
      expect(await repo.isBanned('bad-actor'), isTrue);
      await repo.unbanUser('bad-actor');
      expect(await repo.isBanned('bad-actor'), isFalse);
    });
    test('demo withdraw frees participant spot', () {
      final store = DemoStore.instance;
      store.requests.add(listing(
          capacity: 4, participants: ['o', DemoStore.demoUid]));
      store.applications.add(ApplicationModel(
          id: 'r1_${DemoStore.demoUid}',
          requestId: 'r1',
          ownerId: 'o',
          applicantId: DemoStore.demoUid,
          status: 'active'));
      store.setApplicationStatus('r1_${DemoStore.demoUid}', 'withdrawn');
      final after = store.requests.firstWhere((r) => r.id == 'r1');
      expect(after.participants, isNot(contains(DemoStore.demoUid)));
      store.requests.removeWhere((r) => r.id == 'r1');
      store.applications
          .removeWhere((a) => a.id == 'r1_${DemoStore.demoUid}');
    });
  });
}
