import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/event_ics.dart';
import 'package:mutual_aid_swap_app/core/listing_draft.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';

void main() {
  final start = DateTime(2027, 1, 10, 10, 30);
  RequestModel event({bool group = true, DateTime? at}) => RequestModel(
        id: 'e1',
        ownerId: 'o1',
        ownerName: 'Elif D.',
        title: 'Walking group, coffee; bring a cup',
        description: 'Easy walk.',
        offerCategory: 'social',
        kind: 'offer',
        locationLabel: 'Grasrijk, Eindhoven',
        city: 'Eindhoven',
        capacity: 8,
        groupActivity: group,
        eventStartsAt: at ?? start,
        expiresAt: start.add(const Duration(days: 7)),
      );

  test('group listing with date is an event; legacy JSON stays null', () {
    expect(event().isEvent, isTrue);
    expect(event(group: false).isEvent, isFalse);
    final round = RequestModel.fromJson(event().toJson());
    expect(round.eventStartsAt, start);
    final legacy = event().toJson()..remove('eventStartsAt');
    expect(RequestModel.fromJson(legacy).eventStartsAt, isNull);
    expect(event().copyWith(clearEventStartsAt: true).eventStartsAt, isNull);
  });

  test('ics carries date, escaped summary and approximate area only', () {
    final ics = buildEventIcs(event(), now: DateTime(2027, 1, 1));
    expect(ics, contains('BEGIN:VEVENT'));
    expect(ics, contains('SUMMARY:Walking group\\, coffee\\; bring a cup'));
    expect(ics, contains('LOCATION:Grasrijk\\, Eindhoven'));
    expect(ics, contains('DTSTART:'));
  });

  test('draft round-trips event date', () {
    const draft = ListingDraft(title: 'Walk', groupActivity: true);
    final withDate = ListingDraft(
        title: draft.title, groupActivity: true, eventStartsAt: start);
    expect(ListingDraft.decode(withDate.encode())!.eventStartsAt, start);
  });
}
