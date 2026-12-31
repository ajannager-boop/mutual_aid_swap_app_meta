import 'models/request_model.dart';

/// Builds an .ics calendar file for an event listing. Location is
/// the approximate area label only — never an exact address.
String buildEventIcs(RequestModel event, {DateTime? now}) {
  final start = event.eventStartsAt;
  if (start == null) return '';
  final end = start.add(const Duration(hours: 2));
  String stamp(DateTime d) {
    final u = d.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${u.year}${two(u.month)}${two(u.day)}T'
        '${two(u.hour)}${two(u.minute)}${two(u.second)}Z';
  }

  String esc(String v) => v
      .replaceAll('\\', '\\\\')
      .replaceAll(';', '\\;')
      .replaceAll(',', '\\,')
      .replaceAll('\n', '\\n');

  final location = event.locationLabel.isEmpty
      ? event.city
      : event.locationLabel;
  return [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Elver//Events//EN',
    'BEGIN:VEVENT',
    'UID:${event.id}@elver.web.app',
    'DTSTAMP:${stamp(now ?? DateTime.now())}',
    'DTSTART:${stamp(start)}',
    'DTEND:${stamp(end)}',
    'SUMMARY:${esc(event.title)}',
    'DESCRIPTION:${esc(event.description)}',
    if (location.isNotEmpty) 'LOCATION:${esc(location)}',
    'END:VEVENT',
    'END:VCALENDAR',
    '',
  ].join('\r\n');
}
