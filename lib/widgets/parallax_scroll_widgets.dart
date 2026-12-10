import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Pure scroll-collapse math helper separating parallax animation calculations
/// from hero UI widgets.
///
/// Convert any [SliverAppBar] `currentHeight` into normalized [progress]
/// (`0.0` when expanded, `1.0` when collapsed) plus smooth opacity, scale,
/// and translation curves without layout flicker.
class HeroCollapseMetrics {
  const HeroCollapseMetrics._({
    required this.progress,
    required this.overscroll,
  });

  factory HeroCollapseMetrics.fromExtent({
    required double currentHeight,
    required double minHeight,
    required double maxHeight,
  }) {
    final span = (maxHeight - minHeight).clamp(1.0, double.infinity);
    final raw = (currentHeight - minHeight) / span;
    final progress = (1.0 - raw).clamp(0.0, 1.0);
    final overscroll = (currentHeight - maxHeight).clamp(0.0, 160.0);
    return HeroCollapseMetrics._(progress: progress, overscroll: overscroll);
  }

  /// Normalized collapse ratio: `0.0` (expanded) -> `1.0` (collapsed).
  final double progress;

  /// Extra pull-down height beyond [maxHeight] when overscrolling.
  final double overscroll;

  bool get isCollapsed => progress >= 0.55;

  /// Background image moves slower than scroll (`upward drift` damped).
  double get backgroundParallaxDy =>
      overscroll > 0 ? overscroll * 0.18 : -(progress * 42.0);

  /// Subtle zoom on scroll collapse and gentle pull-to-stretch zoom.
  double get backgroundScale => overscroll > 0
      ? 1.0 + (overscroll / 360.0).clamp(0.0, 0.16)
      : 1.0 + (progress * 0.08);

  /// Hero badge + headline fade, scale, and drift upward smoothly first.
  double get headlineOpacity =>
      Curves.easeOut.transform((1.0 - (progress * 1.95)).clamp(0.0, 1.0));

  double get headlineTranslateY => -(progress * 28.0);

  double get headlineScale => 1.0 - (progress * 0.06);

  /// Full search panel collapses with opacity + scale + upward shift.
  double get searchPanelOpacity => Curves.easeOutCubic.transform(
    (1.0 - ((progress - 0.06) / 0.52)).clamp(0.0, 1.0),
  );

  double get searchPanelScale => 1.0 - (progress * 0.08).clamp(0.0, 0.08);

  double get searchPanelTranslateY => -(progress * 26.0);

  /// Compact pinned search bar fades and slides in smoothly near collapse.
  double get compactBarOpacity => Curves.easeInOutCubic.transform(
    ((progress - 0.42) / 0.40).clamp(0.0, 1.0),
  );

  double get compactBarScale => 0.94 + (compactBarOpacity * 0.06);

  double get compactBarTranslateY => (1.0 - compactBarOpacity) * 14.0;
}

/// Frosted navy-and-cyan compact search bar revealed when the hero search
/// panel collapses during scroll.
class CompactParallaxSearchBar extends StatelessWidget {
  const CompactParallaxSearchBar({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    this.onExpandTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;
  final VoidCallback? onExpandTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.largeBorder,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.heroNavy.withValues(alpha: 0.92),
                AppColors.slateDark.withValues(alpha: 0.88),
              ],
            ),
            borderRadius: AppRadius.largeBorder,
            border: Border.all(
              color: AppColors.skyBright.withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.heroNavy.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: AppGradients.skyAction,
                  borderRadius: AppRadius.mediumBorder,
                ),
                child: Icon(icon, size: 17, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardHeading.copyWith(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.skyBright,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (onExpandTap != null)
                IconButton(
                  tooltip: 'Expand search panel',
                  onPressed: onExpandTap,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.expand_more_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppGradients.skyAction,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: Text(
                    actionLabel,
                    style: AppTypography.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Smoothly animates a below-hero section (such as Offers) upward into the
/// available space as the user begins scrolling down.
class ParallaxScrollLift extends StatelessWidget {
  const ParallaxScrollLift({
    super.key,
    required this.scrollController,
    required this.child,
    this.maxLift = 12.0,
    this.scrollRange = 220.0,
  });

  final ScrollController? scrollController;
  final Widget child;
  final double maxLift;
  final double scrollRange;

  @override
  Widget build(BuildContext context) {
    final controller = scrollController;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (controller == null || disableAnimations) {
      return child;
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final offset = controller.hasClients ? controller.offset : 0.0;
        final t = (offset / scrollRange).clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(t);
        final dy = (1.0 - eased) * maxLift;
        final scale = 0.985 + (eased * 0.015);

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Wraps a hero background visual to add smooth vertical scroll parallax
/// and subtle pull-to-stretch zoom driven by [scrollController].
class ParallaxHeroBackdrop extends StatelessWidget {
  const ParallaxHeroBackdrop({
    super.key,
    required this.scrollController,
    required this.child,
    this.parallaxFactor = 0.42,
    this.enablePullZoom = true,
  });

  final ScrollController? scrollController;
  final Widget child;
  final double parallaxFactor;
  final bool enablePullZoom;

  @override
  Widget build(BuildContext context) {
    final controller = scrollController;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (controller == null || disableAnimations) {
      return child;
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final offset = controller.hasClients ? controller.offset : 0.0;
        final double dy;
        final double scale;
        if (offset < 0 && enablePullZoom) {
          dy = offset * 0.5;
          scale = 1.0 + (-offset / 320).clamp(0.0, 0.22);
        } else {
          dy = (offset * parallaxFactor).clamp(0.0, 220.0);
          scale = 1.0 + (offset / 1400).clamp(0.0, 0.12);
        }

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Applies subtle depth drift and fade to hero text as the user scrolls past.
class ParallaxHeroForeground extends StatelessWidget {
  const ParallaxHeroForeground({
    super.key,
    required this.scrollController,
    required this.child,
    this.driftFactor = 0.16,
    this.fadeDistance = 260,
  });

  final ScrollController? scrollController;
  final Widget child;
  final double driftFactor;
  final double fadeDistance;

  @override
  Widget build(BuildContext context) {
    final controller = scrollController;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (controller == null || disableAnimations) {
      return child;
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final offset = controller.hasClients ? controller.offset : 0.0;
        final clamped = offset < 0 ? 0.0 : offset;
        final dy = (clamped * driftFactor).clamp(0.0, 52.0);
        final opacity = (1.0 - (clamped / fadeDistance)).clamp(0.28, 1.0);

        return Opacity(
          opacity: opacity,
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
      child: child,
    );
  }
}

/// Renders an image with zero-rebuild [Flow] parallax inside any vertical or
/// horizontal scrollable container.
class ParallaxFlowImage extends StatefulWidget {
  const ParallaxFlowImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.semanticLabel,
    this.parallaxExtent = 1.24,
  });

  final String assetPath;
  final BoxFit fit;
  final Alignment alignment;
  final String? semanticLabel;
  final double parallaxExtent;

  @override
  State<ParallaxFlowImage> createState() => _ParallaxFlowImageState();
}

class _ParallaxFlowImageState extends State<ParallaxFlowImage> {
  final GlobalKey _backgroundImageKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final image = Image.asset(
      widget.assetPath,
      key: _backgroundImageKey,
      fit: widget.fit,
      alignment: widget.alignment,
      semanticLabel: widget.semanticLabel,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );

    if (scrollable == null || disableAnimations) {
      return image;
    }

    return Flow(
      delegate: _ParallaxFlowDelegate(
        scrollable: scrollable,
        listItemContext: context,
        backgroundImageKey: _backgroundImageKey,
        extentMultiplier: widget.parallaxExtent,
      ),
      children: [image],
    );
  }
}

class _ParallaxFlowDelegate extends FlowDelegate {
  _ParallaxFlowDelegate({
    required this.scrollable,
    required this.listItemContext,
    required this.backgroundImageKey,
    required this.extentMultiplier,
  }) : super(repaint: scrollable.position);

  final ScrollableState scrollable;
  final BuildContext listItemContext;
  final GlobalKey backgroundImageKey;
  final double extentMultiplier;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    final isHorizontal =
        scrollable.axisDirection == AxisDirection.left ||
        scrollable.axisDirection == AxisDirection.right;
    if (isHorizontal) {
      return BoxConstraints.tightFor(
        width: constraints.maxWidth * extentMultiplier,
        height: constraints.maxHeight,
      );
    }
    return BoxConstraints.tightFor(
      width: constraints.maxWidth,
      height: constraints.maxHeight * extentMultiplier,
    );
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final scrollableBox = scrollable.context.findRenderObject();
    final listItemBox = listItemContext.findRenderObject();
    final bgBox = backgroundImageKey.currentContext?.findRenderObject();
    if (scrollableBox is! RenderBox ||
        listItemBox is! RenderBox ||
        !scrollableBox.hasSize ||
        !listItemBox.hasSize ||
        bgBox is! RenderBox ||
        !bgBox.hasSize) {
      context.paintChild(0);
      return;
    }

    final isHorizontal =
        scrollable.axisDirection == AxisDirection.left ||
        scrollable.axisDirection == AxisDirection.right;

    final listItemOffset = listItemBox.localToGlobal(
      listItemBox.size.center(Offset.zero),
      ancestor: scrollableBox,
    );

    final viewportDimension = scrollable.position.viewportDimension;
    if (viewportDimension <= 0) {
      context.paintChild(0);
      return;
    }

    if (isHorizontal) {
      final scrollFraction = (listItemOffset.dx / viewportDimension).clamp(
        0.0,
        1.0,
      );
      final horizontalAlignment = Alignment(scrollFraction * 2 - 1, 0);
      final childRect = horizontalAlignment.inscribe(
        bgBox.size,
        Offset.zero & context.size,
      );
      context.paintChild(
        0,
        transform: Transform.translate(
          offset: Offset(childRect.left, 0),
        ).transform,
      );
    } else {
      final scrollFraction = (listItemOffset.dy / viewportDimension).clamp(
        0.0,
        1.0,
      );
      final verticalAlignment = Alignment(0, scrollFraction * 2 - 1);
      final childRect = verticalAlignment.inscribe(
        bgBox.size,
        Offset.zero & context.size,
      );
      context.paintChild(
        0,
        transform: Transform.translate(
          offset: Offset(0, childRect.top),
        ).transform,
      );
    }
  }

  @override
  bool shouldRepaint(_ParallaxFlowDelegate oldDelegate) {
    return scrollable != oldDelegate.scrollable ||
        listItemContext != oldDelegate.listItemContext ||
        backgroundImageKey != oldDelegate.backgroundImageKey ||
        extentMultiplier != oldDelegate.extentMultiplier;
  }
}
