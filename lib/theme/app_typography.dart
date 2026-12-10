import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Centralized typography tokens matching the SD Travelers Figma scale.
abstract final class AppTypography {
  static TextStyle _base({
    required double size,
    required FontWeight weight,
    required double height,
    Color? color,
    double letterSpacing = 0,
    List<FontFeature>? fontFeatures,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color ?? AppColors.darkNavy,
      letterSpacing: letterSpacing,
      fontFeatures: fontFeatures,
    );
  }

  static TextStyle get display => _base(
    size: 32,
    weight: FontWeight.w800,
    height: 1.12,
    letterSpacing: -0.7,
    color: AppColors.darkNavy,
  );

  static TextStyle get heading1 => _base(
    size: 30,
    weight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.6,
    color: AppColors.darkNavy,
  );

  static TextStyle get heading2 => _base(
    size: 24,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.4,
    color: AppColors.darkNavy,
  );

  static TextStyle get heading3 => _base(
    size: 20,
    weight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.2,
    color: AppColors.darkNavy,
  );

  static TextStyle get sectionHeading => _base(
    size: 18,
    weight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.2,
    color: AppColors.darkNavy,
  );

  static TextStyle get cardHeading => _base(
    size: 16,
    weight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.1,
    color: AppColors.darkNavy,
  );

  static TextStyle get bodyLarge => _base(
    size: 16,
    weight: FontWeight.w500,
    height: 1.45,
    color: AppColors.bodyText,
  );

  static TextStyle get body => _base(
    size: 14.5,
    weight: FontWeight.w400,
    height: 1.48,
    color: AppColors.bodyText,
  );

  static TextStyle get bodySmall => _base(
    size: 13,
    weight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textMuted,
  );

  static TextStyle get caption => _base(
    size: 12,
    weight: FontWeight.w500,
    height: 1.35,
    color: AppColors.textMuted,
  );

  static TextStyle get button => _base(
    size: 16,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.1,
    color: AppColors.darkNavy,
  );

  static TextStyle get label => _base(
    size: 11,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 1.2,
    color: AppColors.deepTurquoise,
  );

  static TextStyle get price => _base(
    size: 18,
    weight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.2,
    color: AppColors.darkNavy,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get flightTime => _base(
    size: 24,
    weight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.6,
    color: AppColors.inkNavy,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get monoCode => TextStyle(
    fontFamily: 'monospace',
    fontSize: 11.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    color: AppColors.inkNavy,
  );

  /// All font styles preloaded during startup to avoid font swap flashes.
  static List<TextStyle> get preloadStyles => [
    body,
    bodyLarge,
    caption,
    heading1,
    display,
  ];

  /// Maps custom SD Travelers tokens to Material's [TextTheme].
  static TextTheme toTextTheme() {
    return TextTheme(
      displayLarge: display,
      headlineLarge: heading1,
      headlineMedium: heading2,
      headlineSmall: heading3,
      titleLarge: sectionHeading,
      titleMedium: cardHeading,
      bodyLarge: bodyLarge,
      bodyMedium: body,
      bodySmall: bodySmall,
      labelLarge: button,
      labelMedium: caption,
      labelSmall: label,
    );
  }
}
