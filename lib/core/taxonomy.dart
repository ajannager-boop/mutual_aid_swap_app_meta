/// Two-level taxonomy approved 2026-12-25: 12 categories for
/// listings/filters, detailed sub-skills for profiles, listing
/// subcategories and matching. Codes are stable storage values;
/// labels live in AppLocalizations (cat_<code> / skill_<code>).
const List<String> kCategoryCodes = [
  'home_repair',
  'cleaning',
  'food',
  'care',
  'education',
  'tech',
  'transport',
  'vehicle',
  'official',
  'crafts',
  'social',
  'other',
];

const Map<String, List<String>> kSubSkills = {
  'home_repair': ['electrical', 'plumbing', 'painting', 'furniture_assembly', 'carpentry', 'locks', 'garden', 'small_repairs'],
  'cleaning': ['home_cleaning', 'ironing', 'windows', 'moving_help', 'organizing', 'laundry'],
  'food': ['home_cooking', 'baking', 'grocery_shopping', 'meal_delivery', 'special_diet'],
  'care': ['childcare', 'elderly_companion', 'patient_visit', 'pet_care', 'plant_watering', 'house_sitting'],
  'education': ['math', 'science', 'homework', 'exam_prep', 'english', 'turkish', 'dutch', 'german', 'conversation_practice', 'music'],
  'tech': ['phone_computer_help', 'internet_setup', 'software', 'website', 'photo_video', 'cv_documents'],
  'transport': ['car_transport', 'airport_ride', 'heavy_lifting', 'moving_transport', 'bike_delivery'],
  'vehicle': ['bike_repair', 'tire_change', 'jump_start', 'car_maintenance'],
  'official': ['form_filling', 'letter_reading', 'interpreting', 'appointment_companion', 'application_help'],
  'crafts': ['sewing', 'clothing_repair', 'knitting', 'woodwork', 'handmade_gifts'],
  'social': ['walking_buddy', 'running', 'cycling_tour', 'yoga', 'board_games', 'chat_companion'],
  'other': [],
};

/// Sub-skill code -> its category code.
final Map<String, String> kSkillCategory = {
  for (final e in kSubSkills.entries)
    for (final s in e.value) s: e.key,
};

bool isSubSkill(String code) => kSkillCategory.containsKey(code);

/// Legacy category codes (pre-taxonomy data) mapped to the new 12.
const Map<String, String> kLegacyCategoryMap = {
  'handcraft': 'crafts',
  'repair': 'home_repair',
  'lessons': 'education',
  'shopping': 'food',
  'Yemek': 'food',
  'Temizlik': 'cleaning',
  'El İşi': 'crafts',
  'Tamir': 'home_repair',
  'Ders': 'education',
  'Alışveriş': 'food',
  'Bakım': 'care',
  'Diğer': 'other',
  'Tümü': 'all',
};

/// Normalizes any stored category value to a current code; unknown
/// values become 'other' instead of leaking untranslated into the UI.
String categoryCode(String? value) {
  final v = (value ?? '').trim();
  if (v == 'all' || kCategoryCodes.contains(v)) return v;
  return kLegacyCategoryMap[v] ?? 'other';
}

/// Normalizes a stored skill: sub-skill codes pass through, legacy
/// category codes map to their new category (category-level skill).
String skillCode(String? value) {
  final v = (value ?? '').trim();
  if (isSubSkill(v)) return v;
  return categoryCode(v);
}

/// True when [skills] covers [category]: either the category itself
/// (legacy/profile category pick) or any of its sub-skills.
bool skillsCoverCategory(List<String> skills, String category) {
  final cat = categoryCode(category);
  return skills.any((s) => s == cat || kSkillCategory[s] == cat);
}
