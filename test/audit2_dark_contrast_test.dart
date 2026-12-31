// Regression tests for the 2026-12-31 second visual audit:
// dark-mode selected nav colour, FAB contrast colour, and
// singular/plural count strings.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/theme/app_theme.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations_de.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations_en.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations_nl.dart';

void main() {
  test('dark nav bar selected label/icon use the light primary', () {
    final theme = AppTheme.dark();
    final labelStyle = theme.navigationBarTheme.labelTextStyle!
        .resolve({WidgetState.selected});
    expect(labelStyle!.color, AppColors.primaryLight);
    final iconTheme =
        theme.navigationBarTheme.iconTheme!.resolve({WidgetState.selected});
    expect(iconTheme!.color, AppColors.primaryLight);
    final lightLabel = AppTheme.light()
        .navigationBarTheme
        .labelTextStyle!
        .resolve({WidgetState.selected});
    expect(lightLabel!.color, AppColors.primary);
  });

  test('FAB background is the AA orange, not the decorative one', () {
    expect(AppTheme.light().floatingActionButtonTheme.backgroundColor,
        AppColors.accentText);
    expect(AppTheme.dark().floatingActionButtonTheme.backgroundColor,
        AppColors.accentText);
  });

  test('count strings use singular forms for 1 (EN/NL/DE)', () {
    expect(AppLocalizationsEn().digestBody(1, 1, 1),
        '1 open listing · 1 upcoming event · 1 community near you');
    expect(AppLocalizationsEn().digestBody(11, 1, 1),
        '11 open listings · 1 upcoming event · 1 community near you');
    expect(AppLocalizationsEn().openRequestsCount(1), '1 open listing');
    expect(AppLocalizationsNl().openRequestsCount(1), '1 open advertentie');
    expect(AppLocalizationsDe().openRequestsCount(1), '1 offene Anzeige');
    expect(AppLocalizationsEn().listingsWithinKm(1, 5),
        '1 listing within 5 km');
  });
}
