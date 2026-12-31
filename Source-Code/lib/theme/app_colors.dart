import 'package:material_ui/material_ui.dart';

/// Core brand, neutral, and semantic color tokens for Translia.
abstract final class AppColors {
  // Brand palette — Royal Indigo & Bridge Teal with Warm Amber accent
  static const Color indigo = Color(0xFF4338CA);
  static const Color indigoLight = Color(0xFFA5B4FC);
  static const Color indigoSoft = Color(0xFFE0E7FF);
  static const Color indigoDeep = Color(0xFF312E81);

  static const Color teal = Color(0xFF0D9488);
  static const Color tealLight = Color(0xFF5EEAD4);
  static const Color tealSoft = Color(0xFFCCFBF1);
  static const Color tealDeep = Color(0xFF115E59);

  static const Color amber = Color(0xFFD97706);
  static const Color amberLight = Color(0xFFFCD34D);
  static const Color amberSoft = Color(0xFFFEF3C7);
  static const Color amberDeep = Color(0xFF92400E);

  // Light surfaces & neutrals
  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainer = Color(0xFFEEF2FF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);

  // Dark surfaces & neutrals
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF131C31);
  static const Color darkSurfaceContainer = Color(0xFF1B2742);
  static const Color darkSurfaceVariant = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF28354D);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);

  // Semantic colors
  static const Color successLight = Color(0xFF15803D);
  static const Color successSoftLight = Color(0xFFDCFCE7);
  static const Color successDark = Color(0xFF4ADE80);
  static const Color successSoftDark = Color(0xFF14532D);

  static const Color warningLight = Color(0xFFB45309);
  static const Color warningSoftLight = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningSoftDark = Color(0xFF451A03);

  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorSoftLight = Color(0xFFFEE2E2);
  static const Color errorDark = Color(0xFFF87171);
  static const Color errorSoftDark = Color(0xFF450A0A);

  static const Color infoLight = Color(0xFF0284C7);
  static const Color infoSoftLight = Color(0xFFE0F2FE);
  static const Color infoDark = Color(0xFF38BDF8);
  static const Color infoSoftDark = Color(0xFF0C4A6E);

  // Signature gradients
  static const LinearGradient heroGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4338CA), Color(0xFF0D9488)],
  );

  static const LinearGradient heroGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3730A3), Color(0xFF0F766E)],
  );

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: indigo,
    onPrimary: Colors.white,
    primaryContainer: indigoSoft,
    onPrimaryContainer: indigoDeep,
    secondary: teal,
    onSecondary: Colors.white,
    secondaryContainer: tealSoft,
    onSecondaryContainer: tealDeep,
    tertiary: amber,
    onTertiary: Colors.white,
    tertiaryContainer: amberSoft,
    onTertiaryContainer: amberDeep,
    error: errorLight,
    onError: Colors.white,
    errorContainer: errorSoftLight,
    onErrorContainer: Color(0xFF7F1D1D),
    surface: lightSurface,
    onSurface: lightTextPrimary,
    onSurfaceVariant: lightTextSecondary,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: lightBackground,
    surfaceContainer: lightSurfaceVariant,
    surfaceContainerHigh: lightSurfaceContainer,
    surfaceContainerHighest: Color(0xFFE2E8F0),
    outline: Color(0xFFCBD5E1),
    outlineVariant: lightBorder,
    shadow: Color(0x140F172A),
    scrim: Color(0x660F172A),
    inverseSurface: darkSurface,
    onInverseSurface: darkTextPrimary,
    inversePrimary: indigoLight,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: indigoLight,
    onPrimary: Color(0xFF1E1B4B),
    primaryContainer: Color(0xFF312E81),
    onPrimaryContainer: indigoSoft,
    secondary: tealLight,
    onSecondary: Color(0xFF042F2E),
    secondaryContainer: Color(0xFF115E59),
    onSecondaryContainer: tealSoft,
    tertiary: amberLight,
    onTertiary: Color(0xFF451A03),
    tertiaryContainer: Color(0xFF78350F),
    onTertiaryContainer: amberSoft,
    error: errorDark,
    onError: Color(0xFF450A0A),
    errorContainer: errorSoftDark,
    onErrorContainer: Color(0xFFFECACA),
    surface: darkSurface,
    onSurface: darkTextPrimary,
    onSurfaceVariant: darkTextSecondary,
    surfaceContainerLowest: darkBackground,
    surfaceContainerLow: Color(0xFF0F172A),
    surfaceContainer: darkSurfaceContainer,
    surfaceContainerHigh: darkSurfaceVariant,
    surfaceContainerHighest: Color(0xFF334155),
    outline: Color(0xFF475569),
    outlineVariant: darkBorder,
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: lightSurface,
    onInverseSurface: lightTextPrimary,
    inversePrimary: indigo,
  );
}

/// Custom semantic colors accessed via `Theme.of(context).extension<TransliaColors>()`.
@immutable
class TransliaColors extends ThemeExtension<TransliaColors> {
  const TransliaColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.cardBorder,
    required this.mutedText,
    required this.heroGradient,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color cardBorder;
  final Color mutedText;
  final LinearGradient heroGradient;

  static const TransliaColors light = TransliaColors(
    success: AppColors.successLight,
    onSuccess: Colors.white,
    successContainer: AppColors.successSoftLight,
    warning: AppColors.warningLight,
    onWarning: Colors.white,
    warningContainer: AppColors.warningSoftLight,
    info: AppColors.infoLight,
    onInfo: Colors.white,
    infoContainer: AppColors.infoSoftLight,
    cardBorder: AppColors.lightBorder,
    mutedText: AppColors.lightTextMuted,
    heroGradient: AppColors.heroGradientLight,
  );

  static const TransliaColors dark = TransliaColors(
    success: AppColors.successDark,
    onSuccess: Color(0xFF052E16),
    successContainer: AppColors.successSoftDark,
    warning: AppColors.warningDark,
    onWarning: Color(0xFF451A03),
    warningContainer: AppColors.warningSoftDark,
    info: AppColors.infoDark,
    onInfo: Color(0xFF082F49),
    infoContainer: AppColors.infoSoftDark,
    cardBorder: AppColors.darkBorder,
    mutedText: AppColors.darkTextMuted,
    heroGradient: AppColors.heroGradientDark,
  );

  @override
  TransliaColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? cardBorder,
    Color? mutedText,
    LinearGradient? heroGradient,
  }) {
    return TransliaColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
      heroGradient: heroGradient ?? this.heroGradient,
    );
  }

  @override
  TransliaColors lerp(ThemeExtension<TransliaColors>? other, double t) {
    if (other is! TransliaColors) return this;
    return TransliaColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
    );
  }
}

/// Convenience getter for Translia custom semantic colors.
extension TransliaColorsX on BuildContext {
  TransliaColors get transliaColors =>
      Theme.of(this).extension<TransliaColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? TransliaColors.dark
          : TransliaColors.light);
}
