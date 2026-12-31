import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Bilingual typography system supporting English (Plus Jakarta Sans) and
/// Tamil (Noto Sans Tamil) with balanced line heights to prevent glyph clipping.
abstract final class AppTypography {
  static const String englishFontFamily = 'Plus Jakarta Sans';
  static const String tamilFontFamily = 'Noto Sans Tamil';

  static const List<String> englishFallback = <String>[
    tamilFontFamily,
    'sans-serif',
  ];

  static const List<String> tamilFallback = <String>[
    englishFontFamily,
    'sans-serif',
  ];

  /// Creates an English-primary TextStyle that gracefully falls back to Tamil.
  static TextStyle english({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    ).copyWith(fontFamilyFallback: englishFallback);
  }

  /// Creates a Tamil-primary TextStyle with extra vertical breathing room for
  /// vowel signs (matras) above and below the baseline.
  static TextStyle tamil({
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.notoSansTamil(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.5,
      letterSpacing: letterSpacing ?? 0,
      color: color,
    ).copyWith(fontFamilyFallback: tamilFallback);
  }

  /// Builds the app-wide bilingual Material 3 [TextTheme].
  static TextTheme textTheme({
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    return TextTheme(
      displayLarge: english(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        height: 1.18,
        letterSpacing: -0.8,
        color: onSurface,
      ),
      displayMedium: english(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        height: 1.22,
        letterSpacing: -0.5,
        color: onSurface,
      ),
      displaySmall: english(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
        color: onSurface,
      ),
      headlineLarge: english(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      headlineMedium: english(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: onSurface,
      ),
      headlineSmall: english(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.32,
        color: onSurface,
      ),
      titleLarge: english(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: onSurface,
      ),
      titleMedium: english(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      titleSmall: english(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      bodyLarge: english(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: onSurface,
      ),
      bodyMedium: english(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: onSurfaceVariant,
      ),
      bodySmall: english(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: onSurfaceVariant,
      ),
      labelLarge: english(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      labelMedium: english(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.25,
        color: onSurfaceVariant,
      ),
      labelSmall: english(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.4,
        color: onSurfaceVariant,
      ),
    );
  }
}
