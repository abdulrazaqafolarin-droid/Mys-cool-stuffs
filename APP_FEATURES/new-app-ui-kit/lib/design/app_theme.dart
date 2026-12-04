import 'package:flutter/material.dart';

/// Design tokens sampled from the MySchool 8.2.2 bundled UI screenshots
/// (`screen1.png` .. `screen4.png`) and asset palette.
///
/// Re-skin the whole kit by editing this file only.
class AppColors {
  AppColors._();

  // Brand / accents
  static const Color primary = Color(
    0xFFD32F2F,
  ); // crimson (Read more, score badge)
  static const Color primaryDeep = Color(0xFFB71C1C);
  static const Color primarySoft = Color(0xFFFFEBEE);

  // Rose / pink gradient family (news + onboarding backgrounds)
  static const Color rose50 = Color(0xFFFFF1F5);
  static const Color rose100 = Color(0xFFFCE4EC);
  static const Color rose200 = Color(0xFFF8BBD0);
  static const Color rose300 = Color(0xFFF48FB1);

  // Secondary families
  static const Color peach = Color(0xFFFFE8D6);
  static const Color peachStrong = Color(0xFFFFCC80);
  static const Color lavender = Color(0xFFEDE7F6);
  static const Color lavenderStrong = Color(0xFFD1C4E9);
  static const Color indigo = Color(0xFF5E35B1);
  static const Color mint = Color(0xFFE8F5E9);
  static const Color mintStrong = Color(0xFFA5D6A7);

  // Ink / surfaces
  static const Color ink = Color(0xFF1C1B1F);
  static const Color inkMuted = Color(0xFF6B6B6B);
  static const Color inkFaint = Color(0xFF8A8A8A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF7F7F9);
  static const Color outline = Color(0xFFE6E6EA);
  static const Color darkSurface = Color(0xFF121212);
  static const Color darkSurfaceAlt = Color(0xFF1E1E1E);

  // Semantic
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFC62828);
  static const Color gold = Color(0xFFF9A825);
  static const Color silver = Color(0xFF9E9E9E);
  static const Color bronze = Color(0xFFA1887F);

  // Gradients
  static const List<Color> roseGradient = [
    Color(0xFFFFE3EC),
    Color(0xFFF8BBD0),
  ];
  static const List<Color> peachGradient = [
    Color(0xFFFFF3E0),
    Color(0xFFFFE0B2),
  ];
  static const List<Color> mintGradient = [
    Color(0xFFE8F5E9),
    Color(0xFFC8E6C9),
  ];
  static const List<Color> lavenderGradient = [
    Color(0xFFF3EDFF),
    Color(0xFFD9CCFF),
  ];
}

class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: 16);
  static const EdgeInsets card = EdgeInsets.all(16);
}

class AppRadii {
  AppRadii._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> lifted = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, 10)),
  ];
}

class AppTheme {
  AppTheme._();

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.primary,
          secondary: AppColors.indigo,
          surface: isDark ? AppColors.darkSurfaceAlt : AppColors.surface,
          onSurface: isDark ? Colors.white : AppColors.ink,
          error: AppColors.error,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark
          ? AppColors.darkSurface
          : AppColors.surfaceAlt,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        foregroundColor: isDark ? Colors.white : AppColors.ink,
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : AppColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: _textTheme(isDark),
      dividerTheme: DividerThemeData(
        color: isDark ? Colors.white12 : AppColors.outline,
        thickness: 0.8,
        space: 0.8,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? Colors.white : AppColors.ink,
        contentTextStyle: TextStyle(
          color: isDark ? AppColors.ink : Colors.white,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
    );
  }

  static TextTheme _textTheme(bool isDark) {
    final ink = isDark ? Colors.white : AppColors.ink;
    final muted = isDark ? Colors.white70 : AppColors.inkMuted;
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.15,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.25,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.3,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.3,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: ink,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: ink,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: muted,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: muted,
      ),
    );
  }
}
