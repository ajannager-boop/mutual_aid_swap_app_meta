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

CategoryStyle categoryStyle(String category) {
  switch (categoryCode(category)) {
    case 'home_repair':
      return const CategoryStyle(
        Icons.handyman_rounded,
        Color(0xFF6D4C41),
        Color(0xFFEFEBE9),
        [Color(0xFFA1887F), Color(0xFF6D4C41)],
      );
    case 'cleaning':
      return const CategoryStyle(
        Icons.cleaning_services_rounded,
        Color(0xFF0288D1),
        Color(0xFFE1F5FE),
        [Color(0xFF4FC3F7), Color(0xFF0288D1)],
      );
    case 'food':
      return const CategoryStyle(
        Icons.restaurant_rounded,
        Color(0xFFF57C00),
        Color(0xFFFFF3E0),
        [Color(0xFFFFB74D), Color(0xFFF57C00)],
      );
    case 'care':
      return const CategoryStyle(
        Icons.favorite_rounded,
        Color(0xFFC2185B),
        Color(0xFFFCE4EC),
        [Color(0xFFF06292), Color(0xFFC2185B)],
      );
    case 'education':
      return const CategoryStyle(
        Icons.school_rounded,
        Color(0xFF3949AB),
        Color(0xFFE8EAF6),
        [Color(0xFF7986CB), Color(0xFF3949AB)],
      );
    case 'tech':
      return const CategoryStyle(
        Icons.devices_rounded,
        Color(0xFF00838F),
        Color(0xFFE0F7FA),
        [Color(0xFF4DD0E1), Color(0xFF00838F)],
      );
    case 'transport':
      return const CategoryStyle(
        Icons.local_shipping_rounded,
        Color(0xFF558B2F),
        Color(0xFFF1F8E9),
        [Color(0xFF9CCC65), Color(0xFF558B2F)],
      );
    case 'vehicle':
      return const CategoryStyle(
        Icons.pedal_bike_rounded,
        Color(0xFF4527A0),
        Color(0xFFEDE7F6),
        [Color(0xFF9575CD), Color(0xFF4527A0)],
      );
    case 'official':
      return const CategoryStyle(
        Icons.description_rounded,
        Color(0xFF37474F),
        Color(0xFFECEFF1),
        [Color(0xFF90A4AE), Color(0xFF37474F)],
      );
    case 'crafts':
      return const CategoryStyle(
        Icons.palette_rounded,
        Color(0xFF8E24AA),
        Color(0xFFF3E5F5),
        [Color(0xFFBA68C8), Color(0xFF8E24AA)],
      );
    case 'social':
      return const CategoryStyle(
        Icons.groups_rounded,
        Color(0xFF00897B),
        Color(0xFFE0F2F1),
        [Color(0xFF4DB6AC), Color(0xFF00897B)],
      );
    case 'other':
      return const CategoryStyle(
        Icons.category_rounded,
        Color(0xFF546E7A),
        Color(0xFFECEFF1),
        [Color(0xFF546E7A), Color(0xFF263238)],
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
