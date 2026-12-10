import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Soft, low-opacity elevation shadows matching the Glass + Bento system.
abstract final class AppShadows {
  static List<BoxShadow> get soft => [
    BoxShadow(
      color: AppColors.darkNavy.withValues(alpha: 0.05),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> get card => [
    BoxShadow(
      color: AppColors.darkNavy.withValues(alpha: 0.08),
      blurRadius: 28,
      spreadRadius: -4,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> get glass => [
    BoxShadow(
      color: AppColors.darkNavy.withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get floating => [
    BoxShadow(
      color: AppColors.darkNavy.withValues(alpha: 0.1),
      blurRadius: 32,
      spreadRadius: -2,
      offset: const Offset(0, 14),
    ),
  ];

  static List<BoxShadow> get brandMark => [
    BoxShadow(
      color: AppColors.darkNavy.withValues(alpha: 0.08),
      blurRadius: 32,
      spreadRadius: -2,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: AppColors.primaryTurquoise.withValues(alpha: 0.08),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];
}
