/// Stable category codes stored in data (demo store + Firestore).
/// Display names come from AppLocalizations; never store a translated
/// or Turkish name as the value again.
const List<String> kCategoryCodes = [
  'food',
  'cleaning',
  'handcraft',
  'repair',
  'lessons',
  'shopping',
  'care',
  'other',
];

const Map<String, String> _legacyCategoryNames = {
  'Yemek': 'food',
  'Temizlik': 'cleaning',
  'El İşi': 'handcraft',
  'Tamir': 'repair',
  'Ders': 'lessons',
  'Alışveriş': 'shopping',
  'Bakım': 'care',
  'Diğer': 'other',
  'Tümü': 'all',
};

/// Normalizes any stored category value to its stable code.
/// Legacy Turkish names (pre-2026-12-25 data) map to codes; unknown
/// values become 'other' instead of leaking into the UI untranslated.
String categoryCode(String? value) {
  final v = (value ?? '').trim();
  if (v == 'all' || kCategoryCodes.contains(v)) return v;
  return _legacyCategoryNames[v] ?? 'other';
}
