import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  static const Color primary = Color(0xFF00897B);
  static const Color primaryDark = Color(0xFF0B3D36); // deep pine
  static const Color primaryLight = Color(0xFF4DB6AC);
  static const Color accent = Color(0xFFFFB74D);
  static const Color background = Color(0xFFF7F5EF); // warm cream
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF1B2B2F);
  static const Color textMuted = Color(0xFF6B7C82);
  static const Color border = Color(0xFFE1E9EB);

  static const Color darkBackground = Color(0xFF0C171A);
  static const Color darkSurface = Color(0xFF152529);
  static const Color darkBorder = Color(0xFF243C42);
  static const Color darkText = Color(0xFFE8F2F3);
  static const Color darkMuted = Color(0xFF93A8AE);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0B3D36), Color(0xFF00897B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color textOf(BuildContext context) =>
      isDark(context) ? darkText : textDark;

  static Color mutedOf(BuildContext context) =>
      isDark(context) ? darkMuted : textMuted;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? darkBorder : border;

  static Color softOf(BuildContext context) =>
      isDark(context) ? const Color(0xFF1E3238) : const Color(0xFFF0F5F6);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    );
    return _base(scheme, AppColors.background, Colors.white);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    );
    return _base(scheme, AppColors.darkBackground, AppColors.darkSurface);
  }

  static ThemeData _base(ColorScheme scheme, Color scaffold, Color fill) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: scheme.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.6),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
    );
  }
}