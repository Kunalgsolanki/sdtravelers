import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../../travel_booking/controller/travel_booking_controller.dart';
import '../../travel_booking/models/travel_booking_models.dart';
import '../controller/hotel_search_controller.dart';
import '../models/hotel_models.dart';

class HotelResultsScreen extends StatefulWidget {
  const HotelResultsScreen({super.key, required this.criteria});

  final HotelSearchCriteria criteria;

  @override
  State<HotelResultsScreen> createState() => _HotelResultsScreenState();
}

class _HotelResultsScreenState extends State<HotelResultsScreen> {
  late final HotelSearchController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<HotelSearchController>()
        ? Get.find<HotelSearchController>()
        : _initController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.startSearch(widget.criteria);
      _controller.loadHotels(widget.criteria);
    });
  }

  HotelSearchController _initController() {
    HotelSearchBinding().dependencies();
    return Get.find<HotelSearchController>();
  }

  void _showFilters() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _HotelFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = _controller;
    return Obx(() {
      final criteria = provider.criteria.value;
      final hotels = provider.hotels;
      return Scaffold(
        drawer: const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: 68,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.figmaSkyTint,
              foregroundColor: AppColors.inkNavy,
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Curated stays',
                style: AppTypography.cardHeading.copyWith(
                  color: AppColors.inkNavy,
                ),
              ),
              Text(
                '${criteria.destination} · ${criteria.nights} nights · ${criteria.guests} guests',
                style: AppTypography.caption.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          actions: const [AppSidebarMenuButton()],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: _SearchSummary(criteria: criteria),
                ),
                if (provider.error.value != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      provider.error.value!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                if (provider.isLoading.value) const LinearProgressIndicator(),
                if (!isWide) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: TextField(
                      key: const ValueKey('hotel-results-search'),
                      onChanged: provider.setQuery,
                      decoration: InputDecoration(
                        hintText: 'Search hotel or locality',
                        prefixIcon: Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'Filters',
                          onPressed: _showFilters,
                          icon: Badge(
                            isLabelVisible:
                                provider.freeCancellationOnly.value ||
                                provider.breakfastOnly.value ||
                                provider.featuredOnly.value ||
                                provider.luxuryOnly.value ||
                                provider.poolOnly.value ||
                                provider.priceRange.value != HotelPriceRange.any,
                            child: Icon(Icons.tune_rounded),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _HotelSortChips(controller: provider),
                  const SizedBox(height: AppSpacing.sm),
                ],
                Expanded(
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: 264,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.md,
                                  0,
                                  AppSpacing.sm,
                                  AppSpacing.md,
                                ),
                                child: const _HotelFilterPanel(
                                  showApplyButton: false,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSpacing.md,
                                      0,
                                      AppSpacing.md,
                                      AppSpacing.sm,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${hotels.length} stays in ${criteria.destination}',
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  color: AppColors.textMuted,
                                                ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 360,
                                          child: _HotelSortChips(
                                            controller: provider,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: _hotelList(
                                      hotels,
                                      criteria,
                                      provider,
                                      showCount: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : _hotelList(hotels, criteria, provider, showCount: true),
                ),
              ],
            );
          },
        ),
      );
    });
  }

  Widget _hotelList(
    List<Hotel> hotels,
    HotelSearchCriteria criteria,
    HotelSearchController provider, {
    required bool showCount,
  }) {
    if (hotels.isEmpty) {
      return _NoHotels(onReset: () => provider.startSearch(criteria));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      itemCount: hotels.length + (showCount ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (showCount && index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A great stay, found.',
                style: AppTypography.heading3.copyWith(
                  color: AppColors.inkNavy,
                ),
              ),
              Text(
                '${hotels.length} curated stays in ${criteria.destination}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          );
        }
        final hotel = hotels[index - (showCount ? 1 : 0)];
        return HotelListCard(
          hotel: hotel,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.hotelDetails,
            arguments: HotelDetailsArguments(hotel: hotel, criteria: criteria),
          ),
        );
      },
    );
  }
}

class _HotelSortChips extends StatelessWidget {
  const _HotelSortChips({required this.controller});

  final HotelSearchController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentSort = controller.sort.value;
      return SizedBox(
        height: 38,
        child: ListView(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          children: HotelSort.values.map((sort) {
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                label: Text(sort.label),
                selected: currentSort == sort,
                onSelected: (_) => controller.setSort(sort),
                selectedColor: AppColors.inkNavy,
                backgroundColor: AppColors.surface,
                showCheckmark: false,
                side: BorderSide(color: AppColors.borderSubtle),
                labelStyle: AppTypography.caption.copyWith(
                  color: currentSort == sort
                      ? AppColors.surface
                      : AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
                shape: const StadiumBorder(),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}

class HotelListCard extends StatefulWidget {
  const HotelListCard({super.key, required this.hotel, required this.onTap});

  final Hotel hotel;
  final VoidCallback onTap;

  @override
  State<HotelListCard> createState() => _HotelListCardState();
}

class _HotelListCardState extends State<HotelListCard> {
  var _imageIndex = 0;
  var _saved = false;

  @override
  Widget build(BuildContext context) {
    final hotel = widget.hotel;
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.xlBorder,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: AppRadius.xlBorder,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.xlBorder,
            border: Border.all(color: AppColors.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 190,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      itemCount: hotel.imageAssets.length,
                      onPageChanged: (value) =>
                          setState(() => _imageIndex = value),
                      itemBuilder: (_, index) => SmoothAssetImage(
                        assetPath: hotel.imageAssets[index],
                        semanticLabel: hotel.name,
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.inkNavy,
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.warning,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${hotel.userRating.toStringAsFixed(1)} · ${hotel.reviewCount} reviews',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.surface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: Material(
                        color: AppColors.surface,
                        shape: const CircleBorder(),
                        child: IconButton(
                          onPressed: () => setState(() => _saved = !_saved),
                          icon: Icon(
                            _saved
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                          ),
                          color: _saved ? AppColors.error : AppColors.darkNavy,
                          tooltip: 'Save hotel',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surface,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: Text(
                          '${hotel.starRating}-star ${hotel.propertyType}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.surface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: AppRadius.pillBorder,
                        ),
                        child: Text(
                          '${_imageIndex + 1}/${hotel.imageAssets.length}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${hotel.city.toUpperCase()} · ${hotel.propertyType.toUpperCase()}',
                      style: AppTypography.label.copyWith(
                        color: AppColors.deepTurquoise,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (hotel.isFeatured) ...[
                          Icon(
                            Icons.workspace_premium_rounded,
                            size: 16,
                            color: AppColors.deepTurquoise,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            hotel.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.cardHeading,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hotel.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        _Tag(
                          label:
                              '${hotel.ratingLabel} ${hotel.userRating.toStringAsFixed(1)}',
                          color: AppColors.deepTurquoise,
                        ),
                        if (hotel.freeCancellation)
                          const _Tag(
                            label: 'Free cancellation',
                            color: AppColors.success,
                          ),
                        if (hotel.breakfastIncluded)
                          const _Tag(
                            label: 'Breakfast',
                            color: AppColors.warning,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hotel.originalPrice > hotel.pricePerNight)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.successBg,
                                    borderRadius: AppRadius.pillBorder,
                                  ),
                                  child: Text(
                                    'Save ${hotel.discountPercentage}%',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Text(
                                hotel.distanceDescription,
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (hotel.originalPrice > hotel.pricePerNight)
                              Text(
                                formatHotelPrice(hotel.originalPrice),
                                style: AppTypography.caption.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            Text(
                              formatHotelPrice(hotel.pricePerNight),
                              style: AppTypography.price.copyWith(
                                color: AppColors.darkNavy,
                              ),
                            ),
                            Text('/ night', style: AppTypography.caption),
                          ],
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton.filled(
                          onPressed: widget.onTap,
                          tooltip: 'View ${hotel.name}',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.deepTurquoise,
                            foregroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadius.largeBorder,
                            ),
                          ),
                          icon: Icon(Icons.arrow_forward_rounded),
                        ),
                      ],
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
}

class HotelDetailsScreen extends StatefulWidget {
  const HotelDetailsScreen({super.key, required this.arguments});

  final HotelDetailsArguments arguments;

  @override
  State<HotelDetailsScreen> createState() => _HotelDetailsScreenState();
}

class _HotelDetailsScreenState extends State<HotelDetailsScreen> {
  var _imageIndex = 0;
  var _saved = false;
  var _activeSection = 'Overview';
  final _overviewKey = GlobalKey();
  final _roomsKey = GlobalKey();
  final _amenitiesKey = GlobalKey();

  void _openReview(HotelRoom room) {
    final hotel = widget.arguments.hotel;
    final criteria = widget.arguments.criteria;
    final total = room.pricePerNight * criteria.nights * criteria.rooms;
    final draft = TravelBookingDraft(
      kind: TravelBookingKind.hotel,
      title: hotel.name,
      subtitle:
          '${room.name} | ${criteria.nights} nights | ${criteria.rooms} room',
      imageAsset: room.imageAsset,
      totalAmount: total,
      travelDate: criteria.checkIn,
      travellerCount: criteria.guests,
      bookingDetails: {
        'Property': hotel.location,
        'Room': room.name,
        'Rooms': '${criteria.rooms}',
      },
      summaryLines: [
        BookingSummaryLine(
          label: 'Stay dates',
          value:
              '${_formatDate(criteria.checkIn)} - ${_formatDate(criteria.checkOut)}',
        ),
        BookingSummaryLine(label: 'Guests', value: '${criteria.guests} guests'),
        BookingSummaryLine(
          label: '${criteria.nights} nights x ${criteria.rooms} room',
          value: formatHotelPrice(total),
        ),
        const BookingSummaryLine(label: 'Taxes and fees', value: 'Included'),
      ],
    );
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    Get.find<TravelBookingController>().startBooking(draft);
    Navigator.of(context).pushNamed(AppRoutes.bookingSelection);
  }

  Future<void> _selectSection(String section, GlobalKey key) async {
    setState(() => _activeSection = section);
    final target = key.currentContext;
    if (target != null) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: 0.08,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hotel = widget.arguments.hotel;
    final criteria = widget.arguments.criteria;
    return Scaffold(
      drawer: const AppSidebarDrawer(),
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back_rounded),
        ),
        title: Text('Your stay', style: AppTypography.cardHeading),
        actions: [
          const AppSidebarMenuButton(),
          IconButton(
            onPressed: () => setState(() => _saved = !_saved),
            icon: Icon(
              _saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
            color: _saved ? AppColors.error : AppColors.inkNavy,
            tooltip: 'Save hotel',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 270,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(24),
                    ),
                    child: PageView.builder(
                      itemCount: hotel.imageAssets.length,
                      onPageChanged: (value) =>
                          setState(() => _imageIndex = value),
                      itemBuilder: (_, index) => SmoothAssetImage(
                        assetPath: hotel.imageAssets[index],
                        semanticLabel: hotel.name,
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.md,
                    right: AppSpacing.md,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.photo_library_outlined,
                            size: 16,
                            color: AppColors.deepTurquoise,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'All photos · ${_imageIndex + 1}/${hotel.imageAssets.length}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.inkNavy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${hotel.city.toUpperCase()} · ${criteria.nights} NIGHTS',
                    style: AppTypography.label.copyWith(
                      color: AppColors.deepTurquoise,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(hotel.name, style: AppTypography.heading2),
                  const SizedBox(height: AppSpacing.xs),
                  Text(hotel.location, style: AppTypography.bodySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: AppColors.warning,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${hotel.userRating.toStringAsFixed(1)} (${hotel.reviewCount} reviews) · ${hotel.distanceDescription}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.figmaSkyTint,
                      borderRadius: AppRadius.mediumBorder,
                    ),
                    child: Row(
                      children: [
                        _HotelSectionTab(
                          label: 'Overview',
                          selected: _activeSection == 'Overview',
                          onTap: () => _selectSection('Overview', _overviewKey),
                        ),
                        _HotelSectionTab(
                          label: 'Rooms',
                          selected: _activeSection == 'Rooms',
                          onTap: () => _selectSection('Rooms', _roomsKey),
                        ),
                        _HotelSectionTab(
                          label: 'Amenities',
                          selected: _activeSection == 'Amenities',
                          onTap: () =>
                              _selectSection('Amenities', _amenitiesKey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    key: _overviewKey,
                    child: _DetailsOverview(hotel: hotel),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _DateSummary(criteria: criteria),
                  Padding(
                    key: _roomsKey,
                    padding: const EdgeInsets.only(top: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'A stay that suits you',
                          style: AppTypography.sectionHeading,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${hotel.rooms.length} room ${hotel.rooms.length == 1 ? 'type' : 'types'} · ${criteria.rooms} ${criteria.rooms == 1 ? 'room' : 'rooms'} · ${criteria.guests} guests',
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...hotel.rooms.map(
                          (room) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _RoomCard(
                              room: room,
                              onBook: () => _openReview(room),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    key: _amenitiesKey,
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Included in your stay',
                          style: AppTypography.sectionHeading,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: hotel.amenities
                              .map(
                                (amenity) => Chip(
                                  avatar: Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                    color: AppColors.deepTurquoise,
                                  ),
                                  label: Text(amenity),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'About this property',
                    style: AppTypography.sectionHeading,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(hotel.description, style: AppTypography.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PER NIGHT · TAXES INCLUDED',
                      style: AppTypography.label.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 9,
                      ),
                    ),
                    Text(
                      formatHotelPrice(hotel.pricePerNight),
                      style: AppTypography.price.copyWith(
                        color: AppColors.inkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: () => _selectSection('Rooms', _roomsKey),
                    icon: Icon(Icons.arrow_forward_rounded),
                    label: const Text('Choose room'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.deepTurquoise,
                      foregroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.largeBorder,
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

class _HotelSectionTab extends StatelessWidget {
  const _HotelSectionTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.surface : Colors.transparent,
        borderRadius: AppRadius.mediumBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mediumBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: selected ? AppColors.deepTurquoise : AppColors.textMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchSummary extends StatelessWidget {
  const _SearchSummary({required this.criteria});
  final HotelSearchCriteria criteria;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.largeBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: AppColors.deepTurquoise),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  criteria.destination,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${_formatDate(criteria.checkIn)} - ${_formatDate(criteria.checkOut)} | ${criteria.rooms} room, ${criteria.guests} guests',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.tune_rounded),
            tooltip: 'Edit search',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.figmaSkyTint,
              foregroundColor: AppColors.inkNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 5),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: AppRadius.pillBorder,
    ),
    child: Text(
      label,
      style: AppTypography.caption.copyWith(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _NoHotels extends StatelessWidget {
  const _NoHotels({required this.onReset});
  final VoidCallback onReset;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hotel_outlined, size: 48, color: AppColors.textMuted),
          const SizedBox(height: AppSpacing.sm),
          Text('No stays found', style: AppTypography.sectionHeading),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Try removing a filter or use another destination.',
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(onPressed: onReset, child: const Text('Reset search')),
        ],
      ),
    ),
  );
}

class _HotelFilterSheet extends StatelessWidget {
  const _HotelFilterSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.82,
        child: const _HotelFilterPanel(showApplyButton: true),
      ),
    );
  }
}

class _HotelFilterPanel extends StatelessWidget {
  const _HotelFilterPanel({required this.showApplyButton});

  final bool showApplyButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.largeBorder,
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            color: AppColors.figmaNavBg,
            child: Row(
              children: [
                Icon(Icons.tune_rounded, size: 16, color: AppColors.surface),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'REFINE STAYS',
                  style: AppTypography.label.copyWith(color: AppColors.surface),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (!Get.isRegistered<HotelSearchController>()) {
                HotelSearchBinding().dependencies();
              }
              final provider = Get.find<HotelSearchController>();
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                children: [
                  Text('SEARCH PROPERTY', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('refine-hotel-search'),
                    onChanged: provider.setQuery,
                    decoration: const InputDecoration(
                      hintText: 'Hotel name, locality, beach...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(),
                  ),
                  Text('STAY PREFERENCES', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  _FilterCheckTile(
                    label: 'Free Cancellation',
                    selected: provider.freeCancellationOnly.value,
                    onChanged: provider.setFreeCancellationOnly,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _FilterCheckTile(
                    label: 'Breakfast Included',
                    selected: provider.breakfastOnly.value,
                    onChanged: provider.setBreakfastOnly,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _FilterCheckTile(
                    label: 'Featured Stays',
                    selected: provider.featuredOnly.value,
                    onChanged: provider.setFeaturedOnly,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _FilterCheckTile(
                    label: '5-star Luxury Only',
                    selected: provider.luxuryOnly.value,
                    onChanged: provider.setLuxuryOnly,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _FilterCheckTile(
                    label: 'Swimming Pool',
                    selected: provider.poolOnly.value,
                    onChanged: provider.setPoolOnly,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(),
                  ),
                  Text('PRICE PER NIGHT', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  ...HotelPriceRange.values.map(
                    (range) => _PriceRangeTile(
                      label: range.label,
                      selected: provider.priceRange.value == range,
                      onTap: () => provider.setPriceRange(range),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius: AppRadius.largeBorder,
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.success,
                          size: 18,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SD Travelers Best Price Guarantee',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Find a lower price online and we will match it with an extra Rs 500 travel credit.',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showApplyButton) ...[
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Show stays'),
                    ),
                  ],
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _FilterCheckTile extends StatelessWidget {
  const _FilterCheckTile({
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: AppRadius.mediumBorder,
      child: InkWell(
        onTap: () => onChanged(!selected),
        borderRadius: AppRadius.mediumBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppTypography.bodySmall)),
              Checkbox(
                value: selected,
                onChanged: (value) => onChanged(value ?? false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceRangeTile extends StatelessWidget {
  const _PriceRangeTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.deepTurquoise : AppColors.background;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: color,
        borderRadius: AppRadius.mediumBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mediumBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 10,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.bodySmall.copyWith(
                      color: selected ? AppColors.surface : AppColors.darkNavy,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 17,
                    color: AppColors.surface,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailsOverview extends StatelessWidget {
  const _DetailsOverview({required this.hotel});
  final Hotel hotel;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.deepTurquoise,
            borderRadius: AppRadius.mediumBorder,
          ),
          child: Text(
            hotel.userRating.toStringAsFixed(1),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.surface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hotel.ratingLabel,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${hotel.reviewCount} verified guest ratings',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 2),
              Text(hotel.distanceDescription, style: AppTypography.caption),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DateSummary extends StatelessWidget {
  const _DateSummary({required this.criteria});
  final HotelSearchCriteria criteria;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Row(
      children: [
        Icon(Icons.calendar_month_outlined, color: AppColors.deepTurquoise),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            '${_formatDate(criteria.checkIn)} - ${_formatDate(criteria.checkOut)}\n${criteria.nights} nights | ${criteria.rooms} room | ${criteria.guests} guests',
            style: AppTypography.bodySmall,
          ),
        ),
      ],
    ),
  );
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.onBook});
  final HotelRoom room;
  final VoidCallback onBook;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.xlBorder,
      border: Border.all(color: AppColors.borderSubtle),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 150,
          width: double.infinity,
          child: SmoothAssetImage(
            assetPath: room.imageAsset,
            semanticLabel: room.name,
            borderRadius: BorderRadius.zero,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(room.name, style: AppTypography.cardHeading),
              const SizedBox(height: 3),
              Text(
                '${room.bedDescription} | Up to ${room.maxGuests} guests',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.xs),
              ...room.benefits
                  .take(2)
                  .map(
                    (benefit) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_rounded,
                            color: AppColors.success,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(benefit, style: AppTypography.caption),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatHotelPrice(room.originalPrice),
                          style: AppTypography.caption.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        Text(
                          '${formatHotelPrice(room.pricePerNight)} / night',
                          style: AppTypography.cardHeading,
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: onBook,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.deepTurquoise,
                      foregroundColor: AppColors.surface,
                      textStyle: AppTypography.button.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.largeBorder,
                      ),
                    ),
                    child: const Text('Choose room'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]}';
}
