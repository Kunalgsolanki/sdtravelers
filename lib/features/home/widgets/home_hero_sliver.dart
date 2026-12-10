import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../widgets/home/home_website_sections.dart';
import '../models/home_models.dart';

/// SliverAppBar hero section providing smooth scroll-driven background
/// parallax, collapsing glassmorphic search card, and pinned compact search bar.
class WebsiteHeroSliverAppBar extends StatelessWidget {
  const WebsiteHeroSliverAppBar({
    super.key,
    required this.selectedVertical,
    required this.onVerticalChanged,
    required this.onSearchTap,
    required this.onQuickCorridorTap,
    required this.corridors,
    this.scrollController,
  });

  final WebsiteVertical selectedVertical;
  final ValueChanged<WebsiteVertical> onVerticalChanged;
  final VoidCallback onSearchTap;
  final ValueChanged<WebsiteFareCorridor> onQuickCorridorTap;
  final List<WebsiteFareCorridor> corridors;
  final ScrollController? scrollController;

  String _heroImage(bool isDark) {
    if (selectedVertical == WebsiteVertical.flights) {
      return isDark
          ? AppConstants.homeTravelHeroDarkAsset
          : AppConstants.homeTravelHeroLightAsset;
    }
    return switch (selectedVertical) {
      WebsiteVertical.flights => AppConstants.photoFlightWing,
      WebsiteVertical.hotels => AppConstants.homeHotelHeroAsset,
      WebsiteVertical.buses => AppConstants.homeBusHeroAsset,
      WebsiteVertical.tours => AppConstants.homeToursHeroAsset,
    };
  }

  String get _heroHeadline => switch (selectedVertical) {
    WebsiteVertical.flights => 'Book Domestic &\nInternational Flights',
    WebsiteVertical.hotels => 'Curated Resorts &\nHeritage Palaces',
    WebsiteVertical.buses => 'Safe Drive Royal\nLuxury Coaches',
    WebsiteVertical.tours => 'Handcrafted Tours\n& Private Escapes',
  };

  String get _heroBadge => switch (selectedVertical) {
    WebsiteVertical.flights => 'Zero Convenience Fee & Instant E-Boarding Pass',
    WebsiteVertical.hotels => 'Verified 4★ & 5★ Stays · 24h Free Cancellation',
    WebsiteVertical.buses => 'Verified Ladies Seats & Live GPS Coaches',
    WebsiteVertical.tours => 'Private Chauffeur & Boutique Stays Included',
  };

  (IconData, String, String, String) get _compactSummary =>
      switch (selectedVertical) {
        WebsiteVertical.flights => (
          Icons.flight_takeoff_rounded,
          'New Delhi (DEL) → Mumbai (BOM)',
          '1 Adult · Economy · Search Flights',
          'Flights',
        ),
        WebsiteVertical.hotels => (
          Icons.apartment_rounded,
          'Goa, India · Stays',
          '2 Guests · 1 Room · 4★ & 5★',
          'Hotels',
        ),
        WebsiteVertical.buses => (
          Icons.directions_bus_rounded,
          'Ahmedabad → Udaipur',
          'SD Royal Volvo Sleeper',
          'Buses',
        ),
        WebsiteVertical.tours => (
          Icons.explore_rounded,
          'Handcrafted Tour Packages',
          'Kashmir, Kerala, Bali & More',
          'Tours',
        ),
      };

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final heroTextColor = isDark ? Colors.white : AppColors.travelNavy;
    final heroImage = _heroImage(isDark);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final expandedContentHeight =
        selectedVertical == WebsiteVertical.flights ? 430.0 : 386.0;
    final expandedHeight = topPadding + expandedContentHeight;
    const collapsedHeight = 74.0;

    return SliverAppBar(
      pinned: true,
      floating: false,
      snap: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      backgroundColor: isDark ? AppColors.heroNavy : AppColors.figmaSkyTint,
      toolbarHeight: collapsedHeight,
      collapsedHeight: collapsedHeight,
      expandedHeight: expandedHeight,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final metrics = HeroCollapseMetrics.fromExtent(
            currentHeight: constraints.maxHeight,
            minHeight: topPadding + collapsedHeight,
            maxHeight: expandedHeight,
          );
          final compact = _compactSummary;

          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Parallax Hero Background Image
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(
                      0,
                      disableAnimations ? 0 : metrics.backgroundParallaxDy,
                    ),
                    child: Transform.scale(
                      scale: disableAnimations ? 1.0 : metrics.backgroundScale,
                      alignment: Alignment.topCenter,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: Image.asset(
                          heroImage,
                          key: ValueKey(heroImage),
                          fit: BoxFit.cover,
                          alignment: switch (selectedVertical) {
                            WebsiteVertical.buses => const Alignment(0, 0.25),
                            WebsiteVertical.tours => Alignment.bottomCenter,
                            _ => Alignment.topCenter,
                          },
                          width: double.infinity,
                          errorBuilder: (_, _, _) => const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. Dark-navy / ice-blue atmospheric overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: isDark
                          ? AppGradients.darkHeroOverlay
                          : const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x0AFFFFFF),
                                Color(0x14FFFFFF),
                                Color(0xCCF7FAFA),
                              ],
                              stops: [0.0, 0.55, 1.0],
                            ),
                    ),
                  ),
                ),

                // Subtle darkening scrim as the hero collapses behind compact bar
                if (!disableAnimations && metrics.progress > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: AppColors.heroNavy.withValues(
                          alpha: (metrics.progress * 0.55).clamp(0.0, 0.55),
                        ),
                      ),
                    ),
                  ),

                // 3. Collapsing Expanded Hero Content (Badge, Headline, Tabs, Search Card)
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: metrics.isCollapsed,
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minWidth: 0,
                      maxWidth: constraints.maxWidth,
                      minHeight: 0,
                      maxHeight: expandedHeight + 80,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          topPadding + AppSpacing.sm,
                          AppSpacing.md,
                          AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Headline + badge recede smoothly first
                            Opacity(
                              opacity: disableAnimations
                                  ? 1.0
                                  : metrics.headlineOpacity,
                              child: Transform.translate(
                                offset: Offset(
                                  0,
                                  disableAnimations
                                      ? 0
                                      : metrics.headlineTranslateY,
                                ),
                                child: Transform.scale(
                                  scale: disableAnimations
                                      ? 1.0
                                      : metrics.headlineScale,
                                  alignment: Alignment.topLeft,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: AppSpacing.xs),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.md,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.skyBright.withValues(
                                            alpha: 0.16,
                                          ),
                                          borderRadius: AppRadius.pillBorder,
                                          border: Border.all(
                                            color: AppColors.skyBright
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.verified_rounded,
                                              size: 13,
                                              color: AppColors.skyBright,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                _heroBadge,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.caption
                                                    .copyWith(
                                                      color: isDark
                                                          ? Colors.white
                                                          : AppColors
                                                                .travelNavy,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 10.5,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        _heroHeadline,
                                        style: AppTypography.heading1.copyWith(
                                          color: heroTextColor,
                                          fontSize: 27,
                                          height: 1.12,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.base),

                            // Vertical Switcher + Glass Search Card collapse gracefully
                            Opacity(
                              opacity: disableAnimations
                                  ? 1.0
                                  : metrics.searchPanelOpacity,
                              child: Transform.translate(
                                offset: Offset(
                                  0,
                                  disableAnimations
                                      ? 0
                                      : metrics.searchPanelTranslateY,
                                ),
                                child: Transform.scale(
                                  scale: disableAnimations
                                      ? 1.0
                                      : metrics.searchPanelScale,
                                  alignment: Alignment.topCenter,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        padding: EdgeInsets.zero,
                                        child: Row(
                                          children: [
                                            WebsiteVerticalTabChip(
                                              label: 'Flights',
                                              icon:
                                                  Icons.flight_takeoff_rounded,
                                              selected:
                                                  selectedVertical ==
                                                  WebsiteVertical.flights,
                                              darkHero: isDark,
                                              onTap: () => onVerticalChanged(
                                                WebsiteVertical.flights,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            WebsiteVerticalTabChip(
                                              label: 'Hotels',
                                              icon: Icons.apartment_rounded,
                                              selected:
                                                  selectedVertical ==
                                                  WebsiteVertical.hotels,
                                              darkHero: isDark,
                                              onTap: () => onVerticalChanged(
                                                WebsiteVertical.hotels,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            WebsiteVerticalTabChip(
                                              label: 'Buses',
                                              icon:
                                                  Icons.directions_bus_rounded,
                                              selected:
                                                  selectedVertical ==
                                                  WebsiteVertical.buses,
                                              darkHero: isDark,
                                              onTap: () => onVerticalChanged(
                                                WebsiteVertical.buses,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            WebsiteVerticalTabChip(
                                              label: 'Tour Packages',
                                              icon: Icons.explore_rounded,
                                              selected:
                                                  selectedVertical ==
                                                  WebsiteVertical.tours,
                                              darkHero: isDark,
                                              onTap: () => onVerticalChanged(
                                                WebsiteVertical.tours,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      WebsiteHeroSearchCard(
                                        vertical: selectedVertical,
                                        onSearchTap: onSearchTap,
                                      ),
                                      if (selectedVertical ==
                                          WebsiteVertical.flights) ...[
                                        const SizedBox(height: AppSpacing.sm),
                                        SizedBox(
                                          height: 34,
                                          child: ListView.separated(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: corridors.length,
                                            separatorBuilder: (_, _) =>
                                                const SizedBox(
                                                  width: AppSpacing.xs,
                                                ),
                                            itemBuilder: (context, index) {
                                              final corridor = corridors[index];
                                              return GestureDetector(
                                                onTap: () => onQuickCorridorTap(
                                                  corridor,
                                                ),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal:
                                                            AppSpacing.md,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.surface
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                    borderRadius:
                                                        AppRadius.pillBorder,
                                                    border: Border.all(
                                                      color: AppColors.surface
                                                          .withValues(
                                                            alpha: 0.20,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        corridor.routeLabel,
                                                        style: AppTypography
                                                            .caption
                                                            .copyWith(
                                                              color:
                                                                  heroTextColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              fontSize: 11,
                                                            ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 6,
                                                              vertical: 2,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: AppColors
                                                              .surface
                                                              .withValues(
                                                                alpha: 0.16,
                                                              ),
                                                          borderRadius:
                                                              AppRadius
                                                                  .pillBorder,
                                                        ),
                                                        child: Text(
                                                          corridor.priceLabel,
                                                          style: AppTypography
                                                              .caption
                                                              .copyWith(
                                                                color: AppColors
                                                                    .skyBright,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize: 9.5,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 4. Compact Pinned Search Bar shown smoothly when collapsed
                if (metrics.compactBarOpacity > 0.01)
                  Positioned(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    bottom: 10,
                    child: IgnorePointer(
                      ignoring: metrics.compactBarOpacity < 0.25,
                      child: Opacity(
                        opacity: metrics.compactBarOpacity,
                        child: Transform.translate(
                          offset: Offset(0, metrics.compactBarTranslateY),
                          child: Transform.scale(
                            scale: metrics.compactBarScale,
                            child: CompactParallaxSearchBar(
                              icon: compact.$1,
                              title: compact.$2,
                              subtitle: compact.$3,
                              actionLabel: compact.$4,
                              onTap: onSearchTap,
                              onExpandTap: scrollController != null
                                  ? () {
                                      if (scrollController!.hasClients) {
                                        scrollController!.animateTo(
                                          0,
                                          duration: const Duration(
                                            milliseconds: 360,
                                          ),
                                          curve: Curves.easeOutCubic,
                                        );
                                      }
                                    }
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
