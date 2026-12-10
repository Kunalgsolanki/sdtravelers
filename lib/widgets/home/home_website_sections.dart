import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_tab_data.dart';
import '../../features/home/controller/home_controller.dart';
import '../../models/home_tab_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_gradients.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../parallax_scroll_widgets.dart';
import '../smooth_asset_image.dart';
import '../travel_components.dart';

/// Dark-navy hero + 4-vertical tabbed search card adapted from `sd-travels-pied.vercel.app`.
class WebsiteHeroSearchSection extends StatelessWidget {
  const WebsiteHeroSearchSection({
    super.key,
    required this.selectedVertical,
    required this.onVerticalChanged,
    required this.onSearchTap,
    required this.onQuickCorridorTap,
    this.scrollController,
  });

  final WebsiteVertical selectedVertical;
  final ValueChanged<WebsiteVertical> onVerticalChanged;
  final VoidCallback onSearchTap;
  final ValueChanged<WebsiteFareCorridor> onQuickCorridorTap;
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

  @override
  Widget build(BuildContext context) {
    final discovery = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    final corridors =
        discovery?.quickFlightCorridors ?? HomeTabData.quickFlightCorridors;
    final topPadding = MediaQuery.paddingOf(context).top;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final heroTextColor = isDark ? Colors.white : AppColors.travelNavy;
    final heroImage = _heroImage(isDark);

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? const RadialGradient(
                center: Alignment(0.65, -0.45),
                radius: 1.18,
                colors: [
                  Color(0x3320C9E8),
                  Color(0x24123B4A),
                  AppColors.heroNavy,
                ],
                stops: [0.0, 0.42, 1.0],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x2220C9E8),
                  Color(0x16FFFFFF),
                  Color(0xD9F7FAFA),
                ],
                stops: [0.0, 0.56, 1.0],
              ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: ParallaxHeroBackdrop(
                scrollController: scrollController,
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
                            Color(0x08FFFFFF),
                            Color(0xBFF7FAFA),
                          ],
                          stops: [0.0, 0.55, 1.0],
                        ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                topPadding + AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ParallaxHeroForeground(
                    scrollController: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skyBright.withValues(alpha: 0.16),
                            borderRadius: AppRadius.pillBorder,
                            border: Border.all(
                              color: AppColors.skyBright.withValues(alpha: 0.35),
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
                                  style: AppTypography.caption.copyWith(
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.travelNavy,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _heroHeadline,
                          style: AppTypography.heading1.copyWith(
                            color: heroTextColor,
                            fontSize: 28,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                // 4-vertical service switcher
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.zero,
                  child: Row(
                    children: [
                      WebsiteVerticalTabChip(
                        label: 'Flights',
                        icon: Icons.flight_takeoff_rounded,
                        selected: selectedVertical == WebsiteVertical.flights,
                        darkHero: isDark,
                        onTap: () => onVerticalChanged(WebsiteVertical.flights),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      WebsiteVerticalTabChip(
                        label: 'Hotels',
                        icon: Icons.apartment_rounded,
                        selected: selectedVertical == WebsiteVertical.hotels,
                        darkHero: isDark,
                        onTap: () => onVerticalChanged(WebsiteVertical.hotels),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      WebsiteVerticalTabChip(
                        label: 'Buses',
                        icon: Icons.directions_bus_rounded,
                        selected: selectedVertical == WebsiteVertical.buses,
                        darkHero: isDark,
                        onTap: () => onVerticalChanged(WebsiteVertical.buses),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      WebsiteVerticalTabChip(
                        label: 'Tour Packages',
                        icon: Icons.explore_rounded,
                        selected: selectedVertical == WebsiteVertical.tours,
                        darkHero: isDark,
                        onTap: () => onVerticalChanged(WebsiteVertical.tours),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                // Crisp glassmorphic navy-bordered search card — primary booking surface
                WebsiteHeroSearchCard(
                  vertical: selectedVertical,
                  onSearchTap: onSearchTap,
                ),
                if (selectedVertical == WebsiteVertical.flights) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: corridors.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        final corridor = corridors[index];
                        return GestureDetector(
                          onTap: () => onQuickCorridorTap(corridor),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.12),
                              borderRadius: AppRadius.pillBorder,
                              border: Border.all(
                                color: AppColors.surface.withValues(
                                  alpha: 0.18,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  corridor.routeLabel,
                                  style: AppTypography.caption.copyWith(
                                    color: heroTextColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: AppRadius.pillBorder,
                                  ),
                                  child: Text(
                                    corridor.priceLabel,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.skyBright,
                                      fontWeight: FontWeight.w700,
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
        ],
      ),
      ),
    );
  }
}

class WebsiteVerticalTabChip extends StatelessWidget {
  const WebsiteVerticalTabChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.darkHero,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool darkHero;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.microDuration,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.skyAction : null,
          color: selected ? null : Colors.transparent,
          borderRadius: AppRadius.mediumBorder,
          border: Border.all(
            color: selected
                ? Colors.transparent
                : AppColors.surface.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected
                  ? Colors.white
                  : (darkHero ? AppColors.skyBright : AppColors.skyPrimary),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: selected
                    ? Colors.white
                    : (darkHero ? Colors.white : AppColors.travelNavy),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _detailDivider() => Container(
  height: 32,
  width: 1,
  margin: const EdgeInsets.symmetric(horizontal: 7),
  color: AppColors.borderSubtle,
);

class _CompactSearchDetail extends StatelessWidget {
  const _CompactSearchDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          Icon(icon, size: 12, color: AppColors.skyPrimary),
          const SizedBox(width: 3),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                color: AppColors.textMuted,
                fontSize: 7.5,
                letterSpacing: 0.25,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 3),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.caption.copyWith(
          color: AppColors.inkNavy,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class WebsiteHeroSearchCard extends StatelessWidget {
  const WebsiteHeroSearchCard({
    super.key,
    required this.vertical,
    required this.onSearchTap,
  });

  final WebsiteVertical vertical;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (fromLabel, toLabel, metaLabel, ctaText) = switch (vertical) {
      WebsiteVertical.flights => (
        'New Delhi (DEL)',
        'Mumbai (BOM)',
        '1 Adult · Economy · Regular Fare',
        'Search Flights',
      ),
      WebsiteVertical.hotels => (
        'Goa, India',
        'Check-in · Check-out',
        '2 Guests · 1 Room · Verified 4★ & 5★',
        'Search Hotels',
      ),
      WebsiteVertical.buses => (
        'Ahmedabad',
        'Udaipur',
        'SD Royal Volvo Sleeper · Ladies Seats',
        'Search Buses',
      ),
      WebsiteVertical.tours => (
        'Kashmir, Kerala, Bali & More',
        '5N / 6D Handcrafted',
        '3★ / 4★ / 5★ Tiers · Private Chauffeur',
        'Explore Tour Packages',
      ),
    };

    return ClipRRect(
      borderRadius: AppRadius.xlBorder,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: isDark ? 0.88 : 0.94),
            borderRadius: AppRadius.xlBorder,
            border: Border.all(
              color: isDark
                  ? AppColors.skyBright.withValues(alpha: 0.42)
                  : AppColors.deepOcean.withValues(alpha: 0.24),
              width: 1.4,
            ),
            boxShadow: AppShadows.floating,
          ),
          child: Column(
        children: [
          InkWell(
            onTap: onSearchTap,
            borderRadius: AppRadius.largeBorder,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: AppRadius.largeBorder,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vertical == WebsiteVertical.hotels
                                  ? 'DESTINATION'
                                  : vertical == WebsiteVertical.tours
                                  ? 'CURATED ESCAPES'
                                  : 'FROM',
                              style: AppTypography.caption.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              fromLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardHeading.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (vertical == WebsiteVertical.flights ||
                          vertical == WebsiteVertical.buses)
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.figmaSkyTint,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.skyPrimary.withValues(
                                alpha: 0.16,
                              ),
                            ),
                          ),
                          child: Icon(
                            Icons.swap_vert_rounded,
                            color: AppColors.skyPrimary,
                            size: 20,
                          ),
                        ),
                      if (vertical == WebsiteVertical.flights ||
                          vertical == WebsiteVertical.buses)
                        const SizedBox(width: AppSpacing.sm),
                      if (vertical == WebsiteVertical.flights ||
                          vertical == WebsiteVertical.buses)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TO',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                toLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.cardHeading.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Divider(height: 1, color: AppColors.borderSubtle),
                  const SizedBox(height: AppSpacing.sm),
                  if (vertical == WebsiteVertical.flights)
                    Row(
                      children: [
                        Expanded(
                          child: _CompactSearchDetail(
                            icon: Icons.calendar_month_outlined,
                            label: 'DEPARTURE',
                            value: DateFormat('EEE, d MMM').format(
                              DateTime.now().add(const Duration(days: 11)),
                            ),
                          ),
                        ),
                        _detailDivider(),
                        const Expanded(
                          child: _CompactSearchDetail(
                            icon: Icons.people_alt_outlined,
                            label: 'TRAVELLERS',
                            value: '1 Adult',
                          ),
                        ),
                        _detailDivider(),
                        const Expanded(
                          child: _CompactSearchDetail(
                            icon: Icons.airline_seat_recline_normal_outlined,
                            label: 'CLASS',
                            value: 'Economy',
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 14,
                          color: AppColors.skyPrimary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            metaLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.bodyText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppGradients.skyAction,
                borderRadius: AppRadius.largeBorder,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.skyBright.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onSearchTap,
                  borderRadius: AppRadius.largeBorder,
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ctaText,
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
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

/// Filterable Offers section matching the website's All / Flights / Hotels / Buses / Holidays tabs.
class WebsiteOffersSection extends StatefulWidget {
  const WebsiteOffersSection({
    super.key,
    required this.onExploreOffers,
    required this.onOfferTap,
    this.initialCategory = 'All',
  });

  final VoidCallback onExploreOffers;
  final ValueChanged<WebsiteOfferItem> onOfferTap;
  final String initialCategory;

  @override
  State<WebsiteOffersSection> createState() => _WebsiteOffersSectionState();
}

class _WebsiteOffersSectionState extends State<WebsiteOffersSection> {
  static const _categories = ['All', 'Flights', 'Hotels', 'Buses', 'Holidays'];
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    final discovery = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    final offers = discovery?.websiteOffers ?? HomeTabData.websiteOffers;
    final filtered = _selectedCategory == 'All'
        ? offers
        : offers.where((o) => o.category == _selectedCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TravelSectionHeader(
          title: 'Offers for you',
          actionLabel: 'All offers',
          onAction: widget.onExploreOffers,
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final selected = cat == _selectedCategory;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: selected ? AppGradients.skyAction : null,
                    color: selected ? null : AppColors.surface,
                    borderRadius: AppRadius.pillBorder,
                    border: Border.all(
                      color: selected
                          ? Colors.transparent
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    cat,
                    style: AppTypography.caption.copyWith(
                      color: selected ? Colors.white : AppColors.inkNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 158,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final offer = filtered[index];
              return SizedBox(
                width: 306,
                child: TravelSurfaceCard(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  onTap: () => widget.onOfferTap(offer),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        height: double.infinity,
                        child: SmoothAssetImage(
                          assetPath: offer.imagePath,
                          fit: BoxFit.cover,
                          borderRadius: AppRadius.mediumBorder,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.category.toUpperCase(),
                              style: AppTypography.caption.copyWith(
                                color: AppColors.skyPrimary,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              offer.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardHeading.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              offer.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                fontSize: 10.5,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: offer.code),
                                    );
                                    AppHelpers.hapticSelection();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Coupon ${offer.code} copied!',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.turquoiseTint,
                                      borderRadius: AppRadius.smallBorder,
                                      border: Border.all(
                                        color: AppColors.skyPrimary.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      offer.code,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.skyPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      offer.ctaLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.skyPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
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
    );
  }
}

/// Safe Drive Promise 3-card trust strip from the website.
class SafeDrivePromiseStrip extends StatelessWidget {
  const SafeDrivePromiseStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final discovery = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    final trustItems = discovery?.trustItems ?? HomeTabData.trustItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('The Safe Drive Promise', style: AppTypography.sectionHeading),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: trustItems
              .map(
                (item) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: TravelSurfaceCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.turquoiseTint,
                              borderRadius: AppRadius.smallBorder,
                            ),
                            child: Icon(
                              item.icon,
                              size: 16,
                              color: AppColors.skyPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.inkNavy,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                          if (item.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.subtitle!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

/// Traveler Reviews horizontal strip from the website.
class WebsiteReviewsStrip extends StatelessWidget {
  const WebsiteReviewsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final reviews = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>().reviews
        : HomeTabData.reviews;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Loved by Travelers', style: AppTypography.sectionHeading),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 144,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: reviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final review = reviews[index];
              return SizedBox(
                width: 268,
                child: TravelSurfaceCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: AppColors.turquoiseTint,
                            child: Text(
                              review.name[0],
                              style: AppTypography.caption.copyWith(
                                color: AppColors.skyPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  review.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.inkNavy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  review.tripLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 9.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successTint,
                              borderRadius: AppRadius.pillBorder,
                            ),
                            child: Text(
                              '★ ${review.rating}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '"${review.quote}"',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 11.5,
                            height: 1.35,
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
    );
  }
}

/// Footer panorama banner adapted for mobile from `footer-panorama.jpg`.
class WebsiteFooterPanoramaCard extends StatelessWidget {
  const WebsiteFooterPanoramaCard({super.key, required this.onSupportTap});

  final VoidCallback onSupportTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.xlBorder,
      child: SizedBox(
        height: 148,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ParallaxFlowImage(assetPath: AppConstants.footerPanoramaAsset),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.heroNavy.withValues(alpha: 0.90),
                    AppColors.heroNavy.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppConstants.companySubtitle,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.skyBright,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Need help with a booking or custom tour?',
                    style: AppTypography.cardHeading.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: onSupportTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.whatsappGreen,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.support_agent_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '24×7 Travel Concierge',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
