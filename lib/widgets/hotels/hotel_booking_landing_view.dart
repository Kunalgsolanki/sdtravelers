import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_tab_data.dart';
import '../../data/hotel_mock_data.dart';
import '../../models/home_tab_item.dart';
import '../../models/hotel_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_gradients.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../parallax_scroll_widgets.dart';
import '../press_lift_card.dart';
import '../scroll_reveal.dart';
import '../smooth_asset_image.dart';
import '../travel_components.dart';

class _HotelBrandSpotlight {
  const _HotelBrandSpotlight({
    required this.name,
    required this.offer,
    required this.monogram,
    required this.city,
    required this.imagePath,
  });

  final String name;
  final String offer;
  final String monogram;
  final String city;
  final String imagePath;
}

/// Website-aligned mobile Hotel Booking landing & search view adapted from
/// `sd-travels-pied.vercel.app` with scroll-driven parallax animations.
class HotelBookingLandingView extends StatefulWidget {
  const HotelBookingLandingView({
    super.key,
    required this.destination,
    required this.checkIn,
    required this.checkOut,
    required this.rooms,
    required this.guests,
    required this.priceRange,
    required this.onPickDestination,
    required this.onSelectQuickDestination,
    required this.onPickCheckIn,
    required this.onPickCheckOut,
    required this.onPickGuests,
    required this.onPickPriceRange,
    required this.onSearch,
    required this.onOpenHotel,
    required this.onExploreAllStays,
  });

  final String destination;
  final DateTime checkIn;
  final DateTime checkOut;
  final int rooms;
  final int guests;
  final HotelPriceRange priceRange;
  final VoidCallback onPickDestination;
  final ValueChanged<String> onSelectQuickDestination;
  final VoidCallback onPickCheckIn;
  final VoidCallback onPickCheckOut;
  final VoidCallback onPickGuests;
  final VoidCallback onPickPriceRange;
  final VoidCallback onSearch;
  final ValueChanged<Hotel> onOpenHotel;
  final ValueChanged<String> onExploreAllStays;

  @override
  State<HotelBookingLandingView> createState() =>
      _HotelBookingLandingViewState();
}

class _HotelBookingLandingViewState extends State<HotelBookingLandingView> {
  final ScrollController _scrollController = ScrollController();
  bool _freeCancelFilter = false;

  static const _quickCities = <String>[
    'Goa',
    'Udaipur',
    'Jaipur',
    'Manali',
    'Mumbai',
  ];

  static const _brands = <_HotelBrandSpotlight>[
    _HotelBrandSpotlight(
      name: 'Welcomhotel',
      offer: 'Up to 20% Off',
      monogram: 'W',
      city: 'Mumbai',
      imagePath: AppConstants.photoDubaiSkyline,
    ),
    _HotelBrandSpotlight(
      name: 'Tree of Life',
      offer: 'Up to 25% Off',
      monogram: 'T',
      city: 'Jaipur',
      imagePath: AppConstants.photoKeralaBackwaters,
    ),
    _HotelBrandSpotlight(
      name: 'The Hosteller',
      offer: 'Up to 15% Off',
      monogram: 'H',
      city: 'Manali',
      imagePath: AppConstants.photoBaliTemple,
    ),
    _HotelBrandSpotlight(
      name: 'Taj & IHCL',
      offer: 'Up to 18% Off',
      monogram: 'IHCL',
      city: 'Goa',
      imagePath: AppConstants.photoResortPool,
    ),
  ];

  static const _guarantees = <(IconData, String)>[
    (Icons.free_breakfast_outlined, 'Free Breakfast'),
    (Icons.verified_user_outlined, 'Zero Prepayment'),
    (Icons.event_available_outlined, '24h Free Cancel'),
    (Icons.workspace_premium_outlined, 'Best Rate'),
    (Icons.bolt_rounded, 'Instant Booking'),
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final hotelOffers = HomeTabData.websiteOffers
        .where((o) => o.category == 'Hotels')
        .toList();
    final flagshipHotels = HotelMockData.hotels.take(5).toList();

    return ColoredBox(
      color: AppColors.background,
      child: ListView(
        key: const ValueKey('hotel-landing-scroll'),
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          _buildHeroSearchSection(),
          const SizedBox(height: AppSpacing.md),
          _buildGuaranteeStrip(),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBrandsOfTheDay(),
                const SizedBox(height: AppSpacing.lg),
                _buildFlagshipHotels(flagshipHotels),
                const SizedBox(height: AppSpacing.lg),
                _buildOffersSection(hotelOffers),
                const SizedBox(height: AppSpacing.lg),
                _buildForeverBanner(),
                const SizedBox(height: AppSpacing.lg),
                _buildReviewsSection(),
                const SizedBox(height: AppSpacing.lg),
                const SafeDrivePromiseCompact(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSearchSection() {
    return Container(
      color: AppColors.heroNavy,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: ParallaxHeroBackdrop(
                scrollController: _scrollController,
                child: Image.asset(
                  AppConstants.homeHotelHeroAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.heroNavy.withValues(alpha: 0.72),
                      AppColors.heroNavy.withValues(alpha: 0.56),
                      AppColors.heroNavy.withValues(alpha: 0.94),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ParallaxHeroForeground(
                    scrollController: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skyBright.withValues(alpha: 0.18),
                            borderRadius: AppRadius.pillBorder,
                            border: Border.all(
                              color: AppColors.skyBright.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 13,
                                color: AppColors.skyBright,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Verified 4★ & 5★ Stays · Save up to 35%',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Travel, effortlessly.',
                          style: AppTypography.heading1.copyWith(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Book luxury resorts, heritage palaces & curated stays across India.',
                          style: AppTypography.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildSearchCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        boxShadow: AppShadows.floating,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _MiniModeChip(
                label: 'Up to 5 Rooms',
                selected: true,
                onTap: widget.onPickGuests,
              ),
              _MiniModeChip(
                label: 'Free Cancellation',
                selected: _freeCancelFilter,
                onTap: () =>
                    setState(() => _freeCancelFilter = !_freeCancelFilter),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _SearchInputTile(
            label: 'CITY, PROPERTY NAME OR LOCATION',
            value: widget.destination,
            subtitle: 'Popular stays and verified properties',
            icon: Icons.location_on_outlined,
            onTap: widget.onPickDestination,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _SearchInputTile(
                  label: 'CHECK-IN',
                  value: _formatDate(widget.checkIn),
                  icon: Icons.calendar_month_outlined,
                  onTap: widget.onPickCheckIn,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _SearchInputTile(
                  label: 'CHECK-OUT',
                  value: _formatDate(widget.checkOut),
                  icon: Icons.calendar_month_outlined,
                  onTap: widget.onPickCheckOut,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _SearchInputTile(
                  label: 'ROOMS & GUESTS',
                  value:
                      '${widget.rooms} Rm · ${widget.guests} ${widget.guests == 1 ? 'Guest' : 'Guests'}',
                  icon: Icons.people_outline_rounded,
                  onTap: widget.onPickGuests,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _SearchInputTile(
                  label: 'PRICE PER NIGHT',
                  value: widget.priceRange.label,
                  icon: Icons.tune_rounded,
                  onTap: widget.onPickPriceRange,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 30,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _quickCities.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final city = _quickCities[index];
                final active =
                    city.toLowerCase() == widget.destination.toLowerCase();
                return GestureDetector(
                  onTap: () => widget.onSelectQuickDestination(city),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.turquoiseTint
                          : AppColors.surfaceSubtle,
                      borderRadius: AppRadius.pillBorder,
                      border: Border.all(
                        color: active
                            ? AppColors.skyPrimary
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      city,
                      style: AppTypography.caption.copyWith(
                        color: active
                            ? AppColors.skyPrimary
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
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
                  key: const ValueKey('search-hotels-button'),
                  onTap: widget.onSearch,
                  borderRadius: AppRadius.largeBorder,
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Search Hotels',
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                          ),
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
    );
  }

  Widget _buildGuaranteeStrip() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: _guarantees.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final item = _guarantees[index];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.pillBorder,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.$1, size: 14, color: AppColors.skyPrimary),
                const SizedBox(width: 6),
                Text(
                  item.$2,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.inkNavy,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrandsOfTheDay() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TravelSectionHeader(
            title: 'Brands of the Day',
            actionLabel: 'View All',
            onAction: () => widget.onExploreAllStays('All Destinations'),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 156,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _brands.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final brand = _brands[index];
                return SizedBox(
                  width: 144,
                  child: PressLiftCard(
                    onTap: () => widget.onExploreAllStays(brand.city),
                    borderRadius: AppRadius.largeBorder,
                    child: ClipRRect(
                      borderRadius: AppRadius.largeBorder,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ParallaxFlowImage(assetPath: brand.imagePath),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.14),
                                  AppColors.heroNavy.withValues(alpha: 0.88),
                                ],
                                stops: const [0.25, 1.0],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor: Colors.black.withValues(
                                    alpha: 0.65,
                                  ),
                                  child: Text(
                                    brand.monogram,
                                    style: AppTypography.caption.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: brand.monogram.length > 2
                                          ? 9
                                          : 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  brand.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.cardHeading.copyWith(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  brand.offer,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.skyBright,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlagshipHotels(List<Hotel> hotels) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TravelSectionHeader(
          title: 'Handpicked Flagship Hotels',
          actionLabel: 'Explore Stays',
          onAction: () => widget.onExploreAllStays('All Destinations'),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 274,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hotels.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final hotel = hotels[index];
              return SizedBox(
                width: 268,
                child: PressLiftCard(
                  onTap: () => widget.onOpenHotel(hotel),
                  borderRadius: AppRadius.xlBorder,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.xlBorder,
                      border: Border.all(color: AppColors.borderSubtle),
                      boxShadow: AppShadows.soft,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 136,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ParallaxFlowImage(
                                assetPath: hotel.thumbnailAsset,
                                semanticLabel: hotel.name,
                              ),
                              Positioned(
                                top: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.inkNavy,
                                    borderRadius: AppRadius.pillBorder,
                                  ),
                                  child: Text(
                                    '${hotel.starRating}★ ${hotel.propertyType}',
                                    style: AppTypography.caption.copyWith(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: AppRadius.pillBorder,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 12,
                                        color: AppColors.warning,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        hotel.userRating.toStringAsFixed(1),
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.inkNavy,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hotel.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.cardHeading.copyWith(
                                    fontSize: 13.5,
                                    color: AppColors.inkNavy,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 13,
                                      color: AppColors.skyPrimary,
                                    ),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(
                                        hotel.location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (hotel.originalPrice >
                                              hotel.pricePerNight)
                                            Text(
                                              formatHotelPrice(
                                                hotel.originalPrice,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.caption
                                                  .copyWith(
                                                    fontSize: 10,
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                  ),
                                            ),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: RichText(
                                              maxLines: 1,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: formatHotelPrice(
                                                      hotel.pricePerNight,
                                                    ),
                                                    style: AppTypography.price
                                                        .copyWith(
                                                          fontSize: 15,
                                                          color:
                                                              AppColors.inkNavy,
                                                        ),
                                                  ),
                                                  TextSpan(
                                                    text: ' /night',
                                                    style: AppTypography.caption
                                                        .copyWith(fontSize: 10),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: AppGradients.skyAction,
                                        borderRadius: AppRadius.mediumBorder,
                                      ),
                                      child: Text(
                                        'View Room',
                                        style: AppTypography.caption.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOffersSection(List<WebsiteOfferItem> offers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TravelSectionHeader(
          title: 'Hotel Offers',
          actionLabel: 'All Stays',
          onAction: () => widget.onExploreAllStays('All Destinations'),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 152,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: offers.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final offer = offers[index];
              return SizedBox(
                width: 300,
                child: TravelSurfaceCard(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  showShadow: true,
                  onTap: () => widget.onExploreAllStays('All Destinations'),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 92,
                        height: double.infinity,
                        child: SmoothAssetImage(
                          assetPath: offer.imagePath,
                          borderRadius: AppRadius.mediumBorder,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HOTELS & RESORTS',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.skyPrimary,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              offer.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardHeading.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 3),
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

  Widget _buildForeverBanner() {
    return ScrollReveal(
      child: ClipRRect(
        borderRadius: AppRadius.xlBorder,
        child: SizedBox(
          height: 162,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ParallaxFlowImage(assetPath: AppConstants.photoBeachHero),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.heroNavy.withValues(alpha: 0.88),
                      AppColors.heroNavy.withValues(alpha: 0.42),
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
                      'VERIFIED COLLECTION',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.skyBright,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Because some journeys deserve to last forever.',
                      style: AppTypography.heading3.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    GestureDetector(
                      onTap: () => widget.onExploreAllStays('All Destinations'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: Text(
                          'EXPLORE STAYS  →',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.inkNavy,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewsSection() {
    final reviews = HomeTabData.reviews;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Loved Across Flights, Stays & Holidays',
          style: AppTypography.sectionHeading,
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 142,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: reviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final review = reviews[index];
              return SizedBox(
                width: 266,
                child: TravelSurfaceCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  showShadow: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (_) => const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.warning,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            review.rating,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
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
                      Text(
                        '${review.name} · ${review.tripLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.inkNavy,
                          fontWeight: FontWeight.w700,
                          fontSize: 10.5,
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

class _MiniModeChip extends StatelessWidget {
  const _MiniModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.turquoiseTint : AppColors.surfaceSubtle,
          borderRadius: AppRadius.pillBorder,
          border: Border.all(
            color: selected ? AppColors.skyPrimary : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            color: selected ? AppColors.skyPrimary : AppColors.textMuted,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class _SearchInputTile extends StatelessWidget {
  const _SearchInputTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceSubtle,
      borderRadius: AppRadius.mediumBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mediumBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mediumBorder,
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: AppColors.skyPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        fontSize: 8.5,
                        color: AppColors.textMuted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkNavy,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(fontSize: 10),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColors.inkNavy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact 3-pillar Safe Drive Promise row used on booking landing views.
class SafeDrivePromiseCompact extends StatelessWidget {
  const SafeDrivePromiseCompact({super.key});

  @override
  Widget build(BuildContext context) {
    final items = HomeTabData.trustItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Why book with SD Travelers?', style: AppTypography.sectionHeading),
        const SizedBox(height: AppSpacing.sm),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: TravelSurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.turquoiseTint,
                      borderRadius: AppRadius.smallBorder,
                    ),
                    child: Icon(
                      item.icon,
                      size: 18,
                      color: AppColors.skyPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.inkNavy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (item.subtitle != null)
                          Text(item.subtitle!, style: AppTypography.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
