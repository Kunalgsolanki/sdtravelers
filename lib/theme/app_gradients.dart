import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Centralized surface, button, and overlay gradients matching the SD Travelers website.
abstract final class AppGradients {
  static LinearGradient get pageBackground => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: AppColors.activeBrightness == Brightness.dark
        ? const [Color(0xFF0B1220), Color(0xFF111B2A), Color(0xFF101A29)]
        : const [
            Color(0xFFEAF3FF),
            Color(0xFFF8FAFC),
            Color(0xFFEFF6FF),
            Color(0xFFE2ECF9),
          ],
    stops: AppColors.activeBrightness == Brightness.dark
        ? const [0.0, 0.5, 1.0]
        : const [0.0, 0.35, 0.70, 1.0],
  );

  static const LinearGradient splashWash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF0F9FF), Color(0xFFE0F2FE), Color(0xFFF8FAFC)],
  );

  static const LinearGradient skyAction = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.cyanAction, AppColors.cyanAccent, AppColors.skyPrimary],
  );

  static const LinearGradient verifiedBadge = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.skyPrimary, AppColors.indigoVerified],
  );

  static const LinearGradient turquoiseAction = skyAction;

  static const LinearGradient orangeCta = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryOrange, AppColors.deepOrange],
  );

  static const LinearGradient darkHeroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x55123B4A), Color(0x22123B4A), Color(0x6B071124)],
    stops: [0.0, 0.58, 1.0],
  );

  static LinearGradient get festivalBanner => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: const [
      Color(0xFF0F172A),
      AppColors.deepOcean,
      AppColors.skyPrimary,
    ],
  );

  static LinearGradient get glassSurface => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.glassFillStrong, AppColors.glassFill],
  );

  static final LinearGradient heroBottomOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.heroNavy.withValues(alpha: 0),
      AppColors.heroNavy.withValues(alpha: 0.65),
    ],
  );
}
