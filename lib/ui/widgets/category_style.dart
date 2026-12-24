import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

class CategoryStyle {
  final IconData icon;
  final Color color;
  final Color softColor;
  final List<Color> gradient;

  const CategoryStyle(this.icon, this.color, this.softColor, this.gradient);
}

const List<String> kCategories = ['Yemek', 'Temizlik', 'El İşi', 'Diğer'];

/// Display label for a stored category value, in the user's language.
/// Stored values are still the Turkish names; migrating them to stable
/// codes (food/cleaning/...) is the next step, this mapping is the bridge.
String localizedCategory(BuildContext context, String category) {
  final l10n = AppLocalizations.of(context)!;
  switch (category) {
    case 'Yemek':
      return l10n.categoryFood;
    case 'Temizlik':
      return l10n.categoryCleaning;
    case 'El İşi':
      return l10n.categoryHandcraft;
    case 'Tamir':
      return l10n.categoryRepair;
    case 'Ders':
      return l10n.categoryLessons;
    case 'Alışveriş':
      return l10n.categoryShopping;
    case 'Bakım':
      return l10n.categoryCare;
    case 'Tümü':
      return l10n.categoryAll;
    default:
      return l10n.categoryOther;
  }
}

CategoryStyle categoryStyle(String category) {
  switch (category) {
    case 'Yemek':
      return const CategoryStyle(
        Icons.restaurant_rounded,
        Color(0xFFF57C00),
        Color(0xFFFFF3E0),
        [Color(0xFFFFB74D), Color(0xFFF57C00)],
      );
    case 'Temizlik':
      return const CategoryStyle(
        Icons.cleaning_services_rounded,
        Color(0xFF0288D1),
        Color(0xFFE1F5FE),
        [Color(0xFF4FC3F7), Color(0xFF0288D1)],
      );
    case 'El İşi':
      return const CategoryStyle(
        Icons.palette_rounded,
        Color(0xFF8E24AA),
        Color(0xFFF3E5F5),
        [Color(0xFFBA68C8), Color(0xFF8E24AA)],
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