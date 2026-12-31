import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  /// Direction D palette (2026-12-31, user-approved mockup):
  /// warm cream, deep forest green, vivid orange, peach/sage.
  /// Contrast (WCAG): white on primary 9.6:1, primary on cream
  /// 9.0:1, muted on cream 5.6:1. Vivid orange is decorative
  /// only (2.6:1 on cream); orange text/icons use accentText
  /// #C2410C (4.9:1 on cream, white on it 5.2:1).
  static const Color primary = Color(0xFF0B4F3A);
  static const Color primaryDark = Color(0xFF07382A); // deep pine
  static const Color primaryLight = Color(0xFF7ED3B2); // dark-mode fg
  static const Color accent = Color(0xFFF97316); // decorative only
  static const Color accentText = Color(0xFFC2410C);

  /// Deeper orange for text on peach (accentText on peach is
  /// 4.45:1, just under AA; this is 6.3:1) and gradient ends
  /// under white text.
  static const Color accentDeep = Color(0xFF9A3412);
  static const Color background = Color(0xFFFFF7E8); // warm cream
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF1B2B2F);
  static const Color textMuted = Color(0xFF54666D); // >=4.5:1 on cream/white
  static const Color border = Color(0xFFEADFC8);
  static const Color peach = Color(0xFFFDEBD7);
  static const Color sage = Color(0xFFE6F0E4);
  static const Color softCream = Color(0xFFF6EEDD);

  static const Color darkBackground = Color(0xFF0C171A);
  static const Color darkSurface = Color(0xFF152529);
  static const Color darkBorder = Color(0xFF243C42);
  static const Color darkText = Color(0xFFE8F2F3);
  static const Color darkMuted = Color(0xFF93A8AE);

  /// Deep pine -> forest green. Brand hero surfaces; the orange
  /// underline stroke is drawn separately where used.
  static const LinearGradient heroGradient = LinearGradient(
    colors: [
      Color(0xFF07382A),
      Color(0xFF0B4F3A),
      Color(0xFF0E6B57),
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color amber = Color(0xFFF97316);
  static const Color amberDeep = Color(0xFFC2410C);

  /// Orange as *text* on light surfaces (see accentText note).
  /// On dark surfaces the bright orange is already AA.
  static const Color amberText = Color(0xFFC2410C);

  /// Unread badge background: white digits on #C62828 = 5.6:1.
  static const Color badgeRed = Color(0xFFC62828);

  static Color amberOf(BuildContext context) =>
      isDark(context) ? const Color(0xFFFFB74D) : amberText;

  /// Primary as foreground (text/icon) on the current surface:
  /// the filled-button teal is too dark on dark surfaces, so dark
  /// mode uses the light teal (6.5:1 on dark surface).
  static Color primaryOf(BuildContext context) =>
      isDark(context) ? primaryLight : primary;

  /// Pick a light/dark pair for status colours so both themes
  /// keep AA text contrast on tinted chips.
  static Color adaptive(BuildContext context, Color light, Color dark) =>
      isDark(context) ? dark : light;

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
      isDark(context) ? const Color(0xFF1E3238) : softCream;
}

/// Shared design tokens: one radius/spacing scale everywhere.
class AppRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;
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
      // Accessibility: every Material tap target pads to at
      // least 48dp, even visually compact controls.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      }),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
        iconColor: scheme.brightness == Brightness.dark
            ? AppColors.primaryLight
            : AppColors.primary,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: fill,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        showDragHandle: true,
      ),
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Left-aligned brand title everywhere (direction D):
        // centred titles on Communities/Settings clashed with the
        // left-aligned Events/Connections headers.
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: scheme.brightness == Brightness.dark
              ? AppColors.darkText
              : AppColors.primary,
        ),
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: scheme.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            scheme.brightness == Brightness.dark ? fill : AppColors.softCream,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
              color: scheme.brightness == Brightness.dark
                  ? AppColors.primaryLight
                  : AppColors.primary,
              width: 1.6),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.brightness == Brightness.dark
              ? AppColors.primaryLight
              : AppColors.primary,
          side: BorderSide(
              color: scheme.brightness == Brightness.dark
                  ? AppColors.primaryLight
                  : AppColors.primary,
              width: 1.2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.brightness == Brightness.dark
              ? AppColors.primaryLight
              : AppColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.brightness == Brightness.dark
            ? AppColors.darkSurface
            : AppColors.sage,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        side: BorderSide(
          color: scheme.brightness == Brightness.dark
              ? AppColors.darkBorder
              : AppColors.border,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      cardTheme: CardThemeData(
        color: fill,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(
            color: scheme.brightness == Brightness.dark
                ? AppColors.darkBorder
                : AppColors.border,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: fill,
        indicatorColor: AppColors.primary
            .withOpacity(scheme.brightness == Brightness.dark ? 0.32 : 0.14),
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? (scheme.brightness == Brightness.dark
                    ? AppColors.primaryLight
                    : AppColors.primary)
                : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? (scheme.brightness == Brightness.dark
                    ? AppColors.primaryLight
                    : AppColors.primary)
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        // accentText, not the brighter orange: white label needs
        // AA contrast (5.2:1 vs 3.6:1).
        backgroundColor: AppColors.accentText,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(999)),
        ),
        extendedTextStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (scheme.brightness == Brightness.dark
                  ? AppColors.primaryDark
                  : Colors.white)
              : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (scheme.brightness == Brightness.dark
                  ? AppColors.primaryLight
                  : AppColors.primary)
              : scheme.surfaceContainerHighest,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.primary,
          selectedForegroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: fill,
        // Default 40dp side insets leave a 240dp dialog on a
        // 320dp phone; forms (kind selector, date row) overflowed
        // in DE/NL. 20dp keeps dialogs usable on narrow screens.
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        // Default action colour is the seed primary, which is
        // near-invisible on primaryDark; light amber is AA there.
        actionTextColor: const Color(0xFFFFB74D),
        closeIconColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 13),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.brightness == Brightness.dark
            ? AppColors.primaryLight
            : AppColors.primary,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (scheme.brightness == Brightness.dark
                  ? AppColors.primaryLight
                  : AppColors.primary)
              : scheme.onSurfaceVariant,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (scheme.brightness == Brightness.dark
                  ? AppColors.primaryLight
                  : AppColors.primary)
              : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(scheme.brightness == Brightness.dark
            ? AppColors.primaryDark
            : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      badgeTheme: const BadgeThemeData(
        backgroundColor: AppColors.badgeRed,
        textColor: Colors.white,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.brightness == Brightness.dark
            ? AppColors.darkBorder
            : AppColors.border,
        thickness: 1,
      ),
      textTheme: TextTheme(
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        bodyLarge:
            TextStyle(fontSize: 15.5, height: 1.45, color: scheme.onSurface),
        bodyMedium:
            TextStyle(fontSize: 14, height: 1.45, color: scheme.onSurface),
      ),
    );
  }
}
