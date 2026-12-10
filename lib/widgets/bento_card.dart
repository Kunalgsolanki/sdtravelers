import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// Modular Bento surface tile supporting varied sizes, fills, and interactions.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.base),
    this.borderRadius,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.shadows,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppRadius.xlBorder;
    final fillColor = backgroundColor ?? AppColors.surface;
    final outlineColor = borderColor ?? AppColors.borderSubtle;

    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? fillColor : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(color: outlineColor, width: 1),
        boxShadow: shadows ?? AppShadows.soft,
      ),
      child: child,
    );

    if (onTap == null) {
      return box;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: box,
    );
  }
}
