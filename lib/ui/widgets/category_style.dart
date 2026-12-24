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

/// Request categories = the stable codes; labels are localized.
const List<String> kCategories = kCategoryCodes;

/// Display label for a category code (legacy Turkish values are
/// normalized first), in the user's language.
String localizedCategory(BuildContext context, String category) {
  final l10n = AppLocalizations.of(context)!;
  switch (categoryCode(category)) {
    case 'food':
      return l10n.categoryFood;
    case 'cleaning':
      return l10n.categoryCleaning;
    case 'handcraft':
      return l10n.categoryHandcraft;
    case 'repair':
      return l10n.categoryRepair;
    case 'lessons':
      return l10n.categoryLessons;
    case 'shopping':
      return l10n.categoryShopping;
    case 'care':
      return l10n.categoryCare;
    case 'all':
      return l10n.categoryAll;
    default:
      return l10n.categoryOther;
  }
}

CategoryStyle categoryStyle(String category) {
  switch (categoryCode(category)) {
    case 'food':
      return const CategoryStyle(
        Icons.restaurant_rounded,
        Color(0xFFF57C00),
        Color(0xFFFFF3E0),
        [Color(0xFFFFB74D), Color(0xFFF57C00)],
      );
    case 'cleaning':
      return const CategoryStyle(
        Icons.cleaning_services_rounded,
        Color(0xFF0288D1),
        Color(0xFFE1F5FE),
        [Color(0xFF4FC3F7), Color(0xFF0288D1)],
      );
    case 'handcraft':
      return const CategoryStyle(
        Icons.palette_rounded,
        Color(0xFF8E24AA),
        Color(0xFFF3E5F5),
        [Color(0xFFBA68C8), Color(0xFF8E24AA)],
      );
    case 'repair':
      return const CategoryStyle(
        Icons.build_rounded,
        Color(0xFF6D4C41),
        Color(0xFFEFEBE9),
        [Color(0xFFA1887F), Color(0xFF6D4C41)],
      );
    case 'lessons':
      return const CategoryStyle(
        Icons.school_rounded,
        Color(0xFF3949AB),
        Color(0xFFE8EAF6),
        [Color(0xFF7986CB), Color(0xFF3949AB)],
      );
    case 'shopping':
      return const CategoryStyle(
        Icons.shopping_basket_rounded,
        Color(0xFFD81B60),
        Color(0xFFFCE4EC),
        [Color(0xFFF06292), Color(0xFFD81B60)],
      );
    case 'care':
      return const CategoryStyle(
        Icons.favorite_rounded,
        Color(0xFFC62828),
        Color(0xFFFFEBEE),
        [Color(0xFFEF5350), Color(0xFFC62828)],
      );
    default:
      return const CategoryStyle(
        Icons.volunteer_activism_rounded,
        Color(0xFF00897B),
        Color(0xFFE0F2F1),
        [Color(0xFF4DB6AC), Color(0xFF00897B)],
      );
  }
}
