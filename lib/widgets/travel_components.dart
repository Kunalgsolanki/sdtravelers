import 'package:material_ui/material_ui.dart';

import 'app_sidebar_drawer.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/constants.dart';
import 'press_lift_card.dart';
import 'scroll_reveal.dart';
import 'smooth_asset_image.dart';

class TravelSectionHeader extends StatelessWidget {
  const TravelSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ScrollReveal(
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTypography.sectionHeading)),
          if (actionLabel case final label?)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                minimumSize: const Size(0, AppConstants.minTouchTarget),
                foregroundColor: AppColors.deepTurquoise,
              ),
              child: Text(
                '$label  ›',
                style: AppTypography.caption.copyWith(
                  color: AppColors.deepTurquoise,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TravelSurfaceCard extends StatelessWidget {
  const TravelSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color,
    this.borderRadius,
    this.showShadow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BorderRadius? borderRadius;
  final bool showShadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressLiftCard(
      onTap: onTap,
      padding: padding,
      color: color ?? AppColors.surface,
      borderRadius: borderRadius ?? AppRadius.largeBorder,
      baseShadow: showShadow ? AppShadows.soft : const [],
      child: child,
    );
  }
}

class TravelPhotoTile extends StatelessWidget {
  const TravelPhotoTile({
    super.key,
    required this.imagePath,
    required this.title,
    this.subtitle,
    this.height = 132,
    this.width,
    this.borderRadius,
    this.badge,
    this.badgeIcon,
    this.onTap,
  });

  final String imagePath;
  final String title;
  final String? subtitle;
  final double height;
  final double? width;
  final BorderRadius? borderRadius;
  final String? badge;
  final IconData? badgeIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppRadius.largeBorder;

    return SizedBox(
      width: width,
      height: height,
      child: PressLiftCard(
        onTap: onTap,
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SmoothAssetImage(
              assetPath: imagePath,
              borderRadius: BorderRadius.zero,
              semanticLabel: title,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x14001821),
                    Color(0x80001821),
                  ],
                  stops: [0.42, 0.62, 1],
                ),
              ),
            ),
            if (badgeIcon case final icon?)
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.94),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: Icon(icon, size: 18, color: AppColors.darkNavy),
                  ),
                ),
              )
            else if (badge != null)
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.94),
                    borderRadius: AppRadius.smallBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                    child: Text(
                      badge!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.darkNavy,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      shadows: const [
                        Shadow(color: Color(0x99001821), blurRadius: 4),
                      ],
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 10,
                        shadows: const [
                          Shadow(color: Color(0x99001821), blurRadius: 4),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark-navy Figma top header shared across tab and sub-pages.
class FigmaDarkHeader extends StatelessWidget {
  const FigmaDarkHeader({
    super.key,
    required this.kicker,
    required this.title,
    this.onBack,
    this.onMore,
    this.trailing,
  });

  final String kicker;
  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onMore;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.figmaNavBg,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                GestureDetector(
                  onTap: onBack,
                  child: Padding(
                    padding: EdgeInsets.only(right: AppSpacing.xs),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
              Expanded(
                child: Text(
                  kicker.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onMore != null)
                GestureDetector(
                  onTap: onMore,
                  child: Icon(
                    Icons.more_horiz_rounded,
                    color: Colors.white.withValues(alpha: 0.85),
                    size: 20,
                  ),
                )
              else if (Scaffold.maybeOf(context)?.hasDrawer ?? false)
                AppSidebarMenuButton(
                  color: Colors.white.withValues(alpha: 0.85),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.heading2.copyWith(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class TravelTabHeader extends StatelessWidget {
  const TravelTabHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ScrollReveal(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.md,
          AppSpacing.pageHorizontal,
          AppSpacing.base,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.heading2),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: AppTypography.bodySmall),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class TravelEmptyState extends StatelessWidget {
  const TravelEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return TravelSurfaceCard(
      padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
      showShadow: true,
      child: Column(
        children: [
          Container(
            width: compact ? 44 : 56,
            height: compact ? 44 : 56,
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.deepTurquoise),
          ),
          SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.cardHeading,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall,
          ),
          if (actionLabel case final label?) ...[
            SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepOrange,
                foregroundColor: AppColors.darkNavy,
                minimumSize: Size.fromHeight(compact ? 38 : 48),
              ),
              child: Text(label),
            ),
          ],
        ],
      ),
    );
  }
}
