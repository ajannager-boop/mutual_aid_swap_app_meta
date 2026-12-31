import 'package:flutter/material.dart';
import '../../core/categories.dart';
import '../../l10n/app_localizations.dart';

class CategoryStyle {
  final IconData icon;
  final Color color;
  final Color softColor;
  final List<Color> gradient;

  const CategoryStyle(this.icon, this.color, this.softColor, this.gradient);
}

const List<String> kCategories = kCategoryCodes;

String localizedCategory(BuildContext context, String category) {
  final l10n = AppLocalizations.of(context)!;
  switch (categoryCode(category)) {
    case 'home_repair':
      return l10n.cat_home_repair;
    case 'cleaning':
      return l10n.cat_cleaning;
    case 'food':
      return l10n.cat_food;
    case 'care':
      return l10n.cat_care;
    case 'education':
      return l10n.cat_education;
    case 'tech':
      return l10n.cat_tech;
    case 'transport':
      return l10n.cat_transport;
    case 'vehicle':
      return l10n.cat_vehicle;
    case 'official':
      return l10n.cat_official;
    case 'crafts':
      return l10n.cat_crafts;
    case 'social':
      return l10n.cat_social;
    case 'other':
      return l10n.cat_other;
    case 'all':
      return l10n.categoryAll;
    default:
      return l10n.cat_other;
  }
}

/// Label for a sub-skill code; category-level legacy skills fall back
/// to the category label.
String localizedSkill(BuildContext context, String skill) {
  final l10n = AppLocalizations.of(context)!;
  switch (skill) {
    case 'electrical':
      return l10n.skill_electrical;
    case 'plumbing':
      return l10n.skill_plumbing;
    case 'painting':
      return l10n.skill_painting;
    case 'furniture_assembly':
      return l10n.skill_furniture_assembly;
    case 'carpentry':
      return l10n.skill_carpentry;
    case 'locks':
      return l10n.skill_locks;
    case 'garden':
      return l10n.skill_garden;
    case 'small_repairs':
      return l10n.skill_small_repairs;
    case 'home_cleaning':
      return l10n.skill_home_cleaning;
    case 'ironing':
      return l10n.skill_ironing;
    case 'windows':
      return l10n.skill_windows;
    case 'moving_help':
      return l10n.skill_moving_help;
    case 'organizing':
      return l10n.skill_organizing;
    case 'laundry':
      return l10n.skill_laundry;
    case 'home_cooking':
      return l10n.skill_home_cooking;
    case 'baking':
      return l10n.skill_baking;
    case 'grocery_shopping':
      return l10n.skill_grocery_shopping;
    case 'meal_delivery':
      return l10n.skill_meal_delivery;
    case 'special_diet':
      return l10n.skill_special_diet;
    case 'childcare':
      return l10n.skill_childcare;
    case 'elderly_companion':
      return l10n.skill_elderly_companion;
    case 'patient_visit':
      return l10n.skill_patient_visit;
    case 'pet_care':
      return l10n.skill_pet_care;
    case 'plant_watering':
      return l10n.skill_plant_watering;
    case 'house_sitting':
      return l10n.skill_house_sitting;
    case 'math':
      return l10n.skill_math;
    case 'science':
      return l10n.skill_science;
    case 'homework':
      return l10n.skill_homework;
    case 'exam_prep':
      return l10n.skill_exam_prep;
    case 'english':
      return l10n.skill_english;
    case 'turkish':
      return l10n.skill_turkish;
    case 'dutch':
      return l10n.skill_dutch;
    case 'german':
      return l10n.skill_german;
    case 'conversation_practice':
      return l10n.skill_conversation_practice;
    case 'music':
      return l10n.skill_music;
    case 'phone_computer_help':
      return l10n.skill_phone_computer_help;
    case 'internet_setup':
      return l10n.skill_internet_setup;
    case 'software':
      return l10n.skill_software;
    case 'website':
      return l10n.skill_website;
    case 'photo_video':
      return l10n.skill_photo_video;
    case 'cv_documents':
      return l10n.skill_cv_documents;
    case 'car_transport':
      return l10n.skill_car_transport;
    case 'airport_ride':
      return l10n.skill_airport_ride;
    case 'heavy_lifting':
      return l10n.skill_heavy_lifting;
    case 'moving_transport':
      return l10n.skill_moving_transport;
    case 'bike_delivery':
      return l10n.skill_bike_delivery;
    case 'bike_repair':
      return l10n.skill_bike_repair;
    case 'tire_change':
      return l10n.skill_tire_change;
    case 'jump_start':
      return l10n.skill_jump_start;
    case 'car_maintenance':
      return l10n.skill_car_maintenance;
    case 'form_filling':
      return l10n.skill_form_filling;
    case 'letter_reading':
      return l10n.skill_letter_reading;
    case 'interpreting':
      return l10n.skill_interpreting;
    case 'appointment_companion':
      return l10n.skill_appointment_companion;
    case 'application_help':
      return l10n.skill_application_help;
    case 'sewing':
      return l10n.skill_sewing;
    case 'clothing_repair':
      return l10n.skill_clothing_repair;
    case 'knitting':
      return l10n.skill_knitting;
    case 'woodwork':
      return l10n.skill_woodwork;
    case 'handmade_gifts':
      return l10n.skill_handmade_gifts;
    case 'walking_buddy':
      return l10n.skill_walking_buddy;
    case 'running':
      return l10n.skill_running;
    case 'cycling_tour':
      return l10n.skill_cycling_tour;
    case 'yoga':
      return l10n.skill_yoga;
    case 'board_games':
      return l10n.skill_board_games;
    case 'chat_companion':
      return l10n.skill_chat_companion;
    default:
      return localizedCategory(context, skill);
  }
}

/// Direction D warm-earth palette: muted greens, terracotta,
/// bronze and clay (the old rainbow set clashed with the cream /
/// forest / orange identity). Text colours stay dark enough for
/// AA on their soft tints.
CategoryStyle categoryStyle(String category) {
  switch (categoryCode(category)) {
    case 'home_repair':
      return const CategoryStyle(
        Icons.handyman_rounded,
        Color(0xFF8A5A2B),
        Color(0xFFF3E5D3),
        [Color(0xFFC98F4E), Color(0xFF8A5A2B)],
      );
    case 'cleaning':
      return const CategoryStyle(
        Icons.cleaning_services_rounded,
        Color(0xFF2F6F5E),
        Color(0xFFE0EFE7),
        [Color(0xFF5FA88F), Color(0xFF2F6F5E)],
      );
    case 'food':
      return const CategoryStyle(
        Icons.restaurant_rounded,
        Color(0xFF9C5700),
        Color(0xFFFFF3E0),
        [Color(0xFFFFB74D), Color(0xFF9C5700)],
      );
    case 'care':
      return const CategoryStyle(
        Icons.favorite_rounded,
        Color(0xFFA63D40),
        Color(0xFFF9E3E0),
        [Color(0xFFD97762), Color(0xFFA63D40)],
      );
    case 'education':
      return const CategoryStyle(
        Icons.school_rounded,
        Color(0xFF63556E),
        Color(0xFFECE7F0),
        [Color(0xFF9A8AA6), Color(0xFF63556E)],
      );
    case 'tech':
      return const CategoryStyle(
        Icons.devices_rounded,
        Color(0xFF205E63),
        Color(0xFFE0EDED),
        [Color(0xFF4E8D91), Color(0xFF205E63)],
      );
    case 'transport':
      return const CategoryStyle(
        Icons.local_shipping_rounded,
        Color(0xFF527A2E),
        Color(0xFFEAF1DE),
        [Color(0xFF8FAE5C), Color(0xFF527A2E)],
      );
    case 'vehicle':
      return const CategoryStyle(
        Icons.pedal_bike_rounded,
        Color(0xFF8C4A2F),
        Color(0xFFF7E8DD),
        [Color(0xFFC07A4E), Color(0xFF8C4A2F)],
      );
    case 'official':
      return const CategoryStyle(
        Icons.description_rounded,
        Color(0xFF4A5A52),
        Color(0xFFE7ECE8),
        [Color(0xFF7E9186), Color(0xFF4A5A52)],
      );
    case 'crafts':
      return const CategoryStyle(
        Icons.palette_rounded,
        Color(0xFF9C5B3C),
        Color(0xFFF6E9DE),
        [Color(0xFFC98A5E), Color(0xFF9C5B3C)],
      );
    case 'social':
      return const CategoryStyle(
        Icons.groups_rounded,
        Color(0xFF0B4F3A),
        Color(0xFFE6F0E4),
        [Color(0xFF2E7D5B), Color(0xFF0B4F3A)],
      );
    case 'other':
      return const CategoryStyle(
        Icons.category_rounded,
        Color(0xFF5A6B62),
        Color(0xFFE7ECE8),
        [Color(0xFF7E9186), Color(0xFF43534A)],
      );
    default:
      return const CategoryStyle(
        Icons.category_rounded,
        Color(0xFF616161),
        Color(0xFFF5F5F5),
        [Color(0xFFBDBDBD), Color(0xFF616161)],
      );
  }
}
