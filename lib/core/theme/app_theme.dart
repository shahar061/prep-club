import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Builds the app theme. Hebrew uses Rubik for everything, since the Latin
/// display fonts have no Hebrew glyphs.
abstract final class AppTheme {
  static bool _isHebrew(Locale locale) => locale.languageCode == 'he';

  /// Widget tests turn this off: loading font files there finishes after the
  /// test ends and trips the framework's leak checks.
  @visibleForTesting
  static bool useGoogleFonts = true;

  static TextStyle display(Locale locale, {double size = 30, FontWeight weight = FontWeight.w800}) {
    final base = TextStyle(fontSize: size, fontWeight: weight, height: 1.05, color: AppColors.ink);
    if (!useGoogleFonts) return base;
    return _isHebrew(locale) ? GoogleFonts.rubik(textStyle: base) : GoogleFonts.bricolageGrotesque(textStyle: base);
  }

  static TextStyle body(Locale locale) {
    const base = TextStyle(color: AppColors.ink);
    if (!useGoogleFonts) return base;
    return _isHebrew(locale) ? GoogleFonts.rubik(textStyle: base) : GoogleFonts.dmSans(textStyle: base);
  }

  static ThemeData build(Locale locale) {
    final bodyStyle = body(locale);
    TextStyle b(double size, FontWeight w, [Color c = AppColors.ink]) =>
        bodyStyle.copyWith(fontSize: size, fontWeight: w, color: c);

    final textTheme = TextTheme(
      displayLarge: display(locale, size: 40),
      displayMedium: display(locale, size: 34),
      displaySmall: display(locale, size: 30),
      headlineLarge: display(locale, size: 28),
      headlineMedium: display(locale, size: 24),
      headlineSmall: display(locale, size: 20),
      titleLarge: b(18, FontWeight.w700),
      titleMedium: b(16, FontWeight.w700),
      titleSmall: b(15, FontWeight.w700),
      bodyLarge: b(16, FontWeight.w400),
      bodyMedium: b(15, FontWeight.w400),
      bodySmall: b(13, FontWeight.w400, AppColors.inkSoft),
      labelLarge: b(15, FontWeight.w700),
      labelMedium: b(14, FontWeight.w700),
      labelSmall: b(12, FontWeight.w700),
    );

    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.tomato,
      onPrimary: AppColors.ink,
      secondary: AppColors.grape,
      onSecondary: AppColors.ink,
      tertiary: AppColors.lime,
      onTertiary: AppColors.ink,
      error: Color(0xFFD7263D),
      onError: AppColors.white,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      surfaceContainerHighest: AppColors.white,
      outline: AppColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: textTheme,
      splashFactory: NoSplash.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(locale, size: 22),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: b(15, FontWeight.w400, AppColors.inkSoft),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: _inputBorder,
        enabledBorder: _inputBorder,
        focusedBorder: _inputBorder.copyWith(borderSide: const BorderSide(color: AppColors.tomato, width: 2.5)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: b(15, FontWeight.w500, AppColors.cream),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShape.radiusM)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1.5),
    );
  }

  static final _inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppShape.radiusM),
    borderSide: const BorderSide(color: AppColors.ink, width: AppShape.borderWidth),
  );
}
