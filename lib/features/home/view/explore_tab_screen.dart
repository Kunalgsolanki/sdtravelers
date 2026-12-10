import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../models/travel_booking_draft.dart';
import '../../../models/website_vertical_models.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/helpers.dart';
import '../../../widgets/press_lift_card.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../../../widgets/travel_components.dart';
import '../../travel_booking/controller/travel_booking_controller.dart';
import '../controller/home_controller.dart';

enum _ExploreMode { tours, hotels, buses }

class _TourFilterSelection {
  const _TourFilterSelection({
    required this.experience,
    required this.destination,
    required this.duration,
    required this.sort,
  });

  final String experience;
  final String destination;
  final String duration;
  final String sort;
}

class ExploreTabScreen extends StatefulWidget {
  const ExploreTabScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<ExploreTabScreen> createState() => _ExploreTabScreenState();
}

class _ExploreTabScreenState extends State<ExploreTabScreen> {
  _ExploreMode _mode = _ExploreMode.tours;
  final _destinationController = TextEditingController();
  String _selectedExperience = 'All Experiences';
  String _selectedDestination = 'All Trips';
  String _durationFilter = 'All Durations';
  String _tourSort = 'Featured & Recommended';
  String _hotelCityFilter = 'All';

  static const _hotelCities = [
    'All',
    'Goa',
    'Udaipur',
    'Mumbai',
    'Jaipur',
    'Manali',
  ];

  static const _durationOptions = [
    'All Durations',
    'Short (≤4 Days)',
    'Mid (5–7 Days)',
    'Grand (8+ Days)',
  ];

  static const _sortOptions = [
    'Featured & Recommended',
    'Price: low to high',
    'Price: high to low',
  ];

  static const _experienceOptions = [
    'All Experiences',
    'Tour Packages',
    'Group Trips',
    'Luxury Escapes',
  ];

  static const _destinationOptions = [
    'All Trips',
    'Sri Lanka',
    'Kashmir',
    'Kerala',
    'Bali',
    'Meghalaya',
    'Vietnam',
    'Thailand',
  ];

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _openTourDetail(WebsiteTourPackage tour) async {
    final draft = await Navigator.of(context).push<TravelBookingDraft>(
      MaterialPageRoute(builder: (_) => _TourItineraryScreen(tour: tour)),
    );
    if (!mounted || draft == null) return;
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    Get.find<TravelBookingController>().startBooking(draft);
    Navigator.of(context).pushNamed(AppRoutes.bookingSelection);
  }

  void _openHotelDetail(WebsiteHotel hotel) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HotelDetailSheet(hotel: hotel),
    );
  }

  void _openBusSeatMap(WebsiteBusRoute bus) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BusSeatMapSheet(bus: bus),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_mode == _ExploreMode.tours) {
      return ColoredBox(
        color: AppColors.background,
        child: _buildTourSearchPage(),
      );
    }

    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          const FigmaDarkHeader(kicker: 'EXPLORE', title: 'Where to next?'),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Follow your curiosity.',
                  style: AppTypography.heading1.copyWith(
                    color: AppColors.inkNavy,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    _ModeChip(
                      label: 'Tour Packages',
                      icon: Icons.explore_rounded,
                      selected: _mode == _ExploreMode.tours,
                      onTap: () => setState(() => _mode = _ExploreMode.tours),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _ModeChip(
                      label: 'Hotels',
                      icon: Icons.apartment_rounded,
                      selected: _mode == _ExploreMode.hotels,
                      onTap: () => setState(() => _mode = _ExploreMode.hotels),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _ModeChip(
                      label: 'Buses',
                      icon: Icons.directions_bus_rounded,
                      selected: _mode == _ExploreMode.buses,
                      onTap: () => setState(() => _mode = _ExploreMode.buses),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _mode == _ExploreMode.hotels
                ? _buildHotelsList()
                : _buildBusesList(),
          ),
        ],
      ),
    );
  }

  HomeController _homeController() {
    if (!Get.isRegistered<HomeController>()) {
      HomeBinding().dependencies();
    }
    return Get.find<HomeController>();
  }

  Widget _buildTourSearchPage() {
    final discovery = _homeController();
    final tours = _filterTours(discovery.tours);

    return Column(
      children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              _CircleHeaderButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Back to home',
                onTap: () {
                  if (widget.onBack case final onBack?) {
                    onBack();
                  } else {
                    Navigator.of(context).maybePop();
                  }
                },
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Curated tours', style: AppTypography.cardHeading),
                    const SizedBox(height: 2),
                    Text(
                      'Handcrafted by SD Travelers',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              _CircleHeaderButton(
                icon: Icons.favorite_border_rounded,
                tooltip: 'Saved tours',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.wishlist),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          child: Column(
            children: [
              Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.largeBorder,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.skyPrimary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _destinationController,
                        onChanged: (value) {
                          setState(() {
                            _selectedDestination = 'All Trips';
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Where do you want to go?',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.inkNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Filter tours',
                      onPressed: _showTourFilters,
                      icon: Icon(Icons.tune_rounded, color: AppColors.inkNavy),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _experienceOptions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final experience = _experienceOptions[index];
                    return _FilterChipPill(
                      key: ValueKey('tour-experience-$experience'),
                      label: experience,
                      selected: _selectedExperience == experience,
                      onTap: () =>
                          setState(() => _selectedExperience = experience),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('POPULAR DESTINATIONS', style: AppTypography.label),
              ),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _destinationOptions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final destination = _destinationOptions[index];
                    return _TourDestinationChip(
                      key: ValueKey('tour-destination-$destination'),
                      label: destination,
                      selected: _selectedDestination == destination,
                      onTap: () => setState(() {
                        _selectedDestination = destination;
                        _destinationController.clear();
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text('Duration', style: AppTypography.cardHeading),
                  ),
                  TextButton.icon(
                    key: const ValueKey('tour-sort-filter'),
                    onPressed: () async {
                      final value = await _showFilterPicker(
                        title: 'Sort by',
                        options: _sortOptions,
                        selected: _tourSort,
                      );
                      if (value != null) setState(() => _tourSort = value);
                    },
                    icon: const Icon(Icons.tune_rounded, size: 16),
                    label: Text(
                      _tourSort == 'Featured & Recommended'
                          ? 'Sort'
                          : _tourSort,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _durationOptions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final duration = _durationOptions[index];
                    return _FilterChipPill(
                      key: ValueKey('tour-duration-$duration'),
                      label: _durationChipLabel(duration),
                      selected: _durationFilter == duration,
                      onTap: () => setState(() => _durationFilter = duration),
                    );
                  },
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
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'A little paradise, found.',
                  style: AppTypography.heading3.copyWith(fontSize: 18),
                ),
              ),
              Text(
                '${tours.length} curated ${tours.length == 1 ? 'trip' : 'trips'}',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
        Expanded(
          child: tours.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      'No curated trips found. Try another destination or duration.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  children: [
                    ...tours.map(
                      (tour) => _TourCard(
                        key: ValueKey(tour.id),
                        tour: tour,
                        onTap: () => _openTourDetail(tour),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const _TourTrustBanner(),
                    const SizedBox(height: AppSpacing.md),
                    const _TourExpertBanner(),
                  ],
                ),
        ),
      ],
    );
  }

  List<WebsiteTourPackage> _filterTours(List<WebsiteTourPackage> tours) {
    final query = _destinationController.text.trim().toLowerCase();
    final filtered = tours.where((tour) {
      if (_selectedExperience != 'All Experiences' &&
          tour.style != _selectedExperience) {
        return false;
      }
      if (_selectedDestination != 'All Trips' &&
          _destinationForTour(tour) != _selectedDestination) {
        return false;
      }
      if (query.isNotEmpty &&
          !'${tour.country} ${tour.destination} ${tour.title}'
              .toLowerCase()
              .contains(query)) {
        return false;
      }
      if (_durationFilter != 'All Durations') {
        final days = int.tryParse(
          RegExp(
                r'(\d+)\s*days?',
                caseSensitive: false,
              ).firstMatch(tour.durationLabel)?.group(1) ??
              '',
        );
        if (days == null ||
            (_durationFilter == 'Short (≤4 Days)' && days > 4) ||
            (_durationFilter == 'Mid (5–7 Days)' && (days < 5 || days > 7)) ||
            (_durationFilter == 'Grand (8+ Days)' && days < 8)) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_tourSort) {
      case 'Price: low to high':
        filtered.sort((a, b) => a.basePrice.compareTo(b.basePrice));
        break;
      case 'Price: high to low':
        filtered.sort((a, b) => b.basePrice.compareTo(a.basePrice));
        break;
    }
    return filtered;
  }

  String _destinationForTour(WebsiteTourPackage tour) {
    final searchable = '${tour.id} ${tour.title}'.toLowerCase();
    for (final destination in _destinationOptions.skip(1)) {
      if (searchable.contains(destination.toLowerCase())) return destination;
    }
    return tour.country;
  }

  String _durationChipLabel(String duration) => switch (duration) {
    'All Durations' => 'All',
    'Short (≤4 Days)' => 'Short (≤4 Days)',
    'Mid (5–7 Days)' => 'Mid (5–7 Days)',
    'Grand (8+ Days)' => 'Grand (8+ Days)',
    _ => duration,
  };

  Future<String?> _showFilterPicker({
    required String title,
    required List<String> options,
    required String selected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.sectionHeading),
              const SizedBox(height: AppSpacing.sm),
              ...options.map(
                (option) => InkWell(
                  onTap: () => Navigator.of(context).pop(option),
                  borderRadius: AppRadius.mediumBorder,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.inkNavy,
                              fontWeight: option == selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (option == selected)
                          Icon(
                            Icons.check_rounded,
                            color: AppColors.skyPrimary,
                          ),
                      ],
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

  Future<void> _showTourFilters() async {
    var selectedExperience = _selectedExperience;
    var selectedDestination = _selectedDestination;
    var selectedDuration = _durationFilter;
    var selectedSort = _tourSort;

    final filters = await showModalBottomSheet<_TourFilterSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Widget optionSection({
            required String title,
            required List<String> options,
            required String selected,
            required ValueChanged<String> onSelected,
          }) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.cardHeading),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: options.map((option) {
                    final isSelected = option == selected;
                    return FilterChip(
                      label: Text(option),
                      selected: isSelected,
                      showCheckmark: false,
                      onSelected: (_) => onSelected(option),
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.figmaSkyTint,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.skyPrimary
                            : AppColors.borderSubtle,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.pillBorder,
                      ),
                      labelStyle: AppTypography.caption.copyWith(
                        color: isSelected
                            ? AppColors.skyPrimary
                            : AppColors.inkNavy,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
              ],
            );
          }

          return Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Filter tours',
                            style: AppTypography.sectionHeading,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close filters',
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    optionSection(
                      title: 'Experience',
                      options: _experienceOptions,
                      selected: selectedExperience,
                      onSelected: (value) =>
                          setSheetState(() => selectedExperience = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    optionSection(
                      title: 'Destination',
                      options: _destinationOptions,
                      selected: selectedDestination,
                      onSelected: (value) =>
                          setSheetState(() => selectedDestination = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    optionSection(
                      title: 'Trip duration',
                      options: _durationOptions,
                      selected: selectedDuration,
                      onSelected: (value) =>
                          setSheetState(() => selectedDuration = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    optionSection(
                      title: 'Sort by',
                      options: _sortOptions,
                      selected: selectedSort,
                      onSelected: (value) =>
                          setSheetState(() => selectedSort = value),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(sheetContext).pop(
                              const _TourFilterSelection(
                                experience: 'All Experiences',
                                destination: 'All Trips',
                                duration: 'All Durations',
                                sort: 'Featured & Recommended',
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.inkNavy,
                              side: BorderSide(color: AppColors.borderSubtle),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.largeBorder,
                              ),
                            ),
                            child: Text(
                              'Reset',
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(sheetContext).pop(
                              _TourFilterSelection(
                                experience: selectedExperience,
                                destination: selectedDestination,
                                duration: selectedDuration,
                                sort: selectedSort,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.skyPrimary,
                              foregroundColor: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.largeBorder,
                              ),
                              textStyle: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text('Apply filters'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (!mounted || filters == null) return;
    setState(() {
      _selectedExperience = filters.experience;
      _selectedDestination = filters.destination;
      _durationFilter = filters.duration;
      _tourSort = filters.sort;
    });
  }

  Widget _buildHotelsList() {
    final hotelsData = _homeController().hotels;
    final hotels = _hotelCityFilter == 'All'
        ? hotelsData
        : hotelsData.where((h) => h.city == _hotelCityFilter).toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _hotelCities.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (context, index) {
              final city = _hotelCities[index];
              return _FilterChipPill(
                label: city,
                selected: city == _hotelCityFilter,
                onTap: () => setState(() => _hotelCityFilter = city),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ...hotels.map(
          (hotel) =>
              _HotelCard(hotel: hotel, onTap: () => _openHotelDetail(hotel)),
        ),
      ],
    );
  }

  Widget _buildBusesList() {
    final buses = _homeController().buses;
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: buses.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final bus = buses[index];
        return _BusCard(bus: bus, onTap: () => _openBusSeatMap(bus));
      },
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.figmaPillSelected : AppColors.surface,
            borderRadius: AppRadius.pillBorder,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? AppColors.skyPrimary : AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.inkNavy,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 11,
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

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    super.key,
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
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.skyAction : null,
          color: selected ? null : AppColors.surface,
          borderRadius: AppRadius.pillBorder,
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            color: selected ? AppColors.surface : AppColors.inkNavy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _TourDestinationChip extends StatelessWidget {
  const _TourDestinationChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (label) {
    'All Trips' => Icons.explore_rounded,
    'Sri Lanka' => Icons.park_rounded,
    'Kashmir' => Icons.landscape_rounded,
    'Kerala' => Icons.waves_rounded,
    'Bali' => Icons.wb_sunny_outlined,
    'Meghalaya' => Icons.waterfall_chart_rounded,
    'Vietnam' => Icons.sailing_rounded,
    'Thailand' => Icons.beach_access_rounded,
    _ => Icons.place_rounded,
  };

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.skyPrimary : AppColors.surface,
    borderRadius: AppRadius.pillBorder,
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pillBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: AppRadius.pillBorder,
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _icon,
              size: 16,
              color: selected ? AppColors.surface : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: selected ? AppColors.surface : AppColors.inkNavy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CircleHeaderButton extends StatelessWidget {
  const _CircleHeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: AppColors.inkNavy, size: 21),
      ),
    );
  }
}

class _TourTrustBanner extends StatelessWidget {
  const _TourTrustBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.figmaSkyTint.withValues(alpha: 0.55),
        borderRadius: AppRadius.largeBorder,
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: AppColors.skyPrimary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Private itineraries. Zero hidden costs.',
            style: AppTypography.caption.copyWith(color: AppColors.inkNavy),
          ),
        ],
      ),
    );
  }
}

class _TourExpertBanner extends StatelessWidget {
  const _TourExpertBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.figmaNavBg,
        borderRadius: AppRadius.largeBorder,
      ),
      child: Row(
        children: [
          Icon(
            Icons.headset_mic_outlined,
            color: AppColors.skyBright,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Not sure where to start?',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Talk to a destination expert',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.surface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.surface),
        ],
      ),
    );
  }
}

class _TourCard extends StatefulWidget {
  const _TourCard({super.key, required this.tour, required this.onTap});

  final WebsiteTourPackage tour;
  final VoidCallback onTap;

  @override
  State<_TourCard> createState() => _TourCardState();
}

class _TourCardState extends State<_TourCard> {
  bool _isSaved = false;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('en_IN');
    final tour = widget.tour;
    final savings = tour.originalPrice > tour.basePrice
        ? tour.originalPrice - tour.basePrice
        : 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: PressLiftCard(
        onTap: widget.onTap,
        borderRadius: AppRadius.xlBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 214,
                  width: double.infinity,
                  child: SmoothAssetImage(
                    assetPath: tour.imagePath,
                    fit: BoxFit.cover,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.xl),
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.figmaNavBg,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: AppColors.surface,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            tour.rating,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Material(
                    color: AppColors.surface,
                    elevation: 3,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: _isSaved ? 'Remove saved tour' : 'Save tour',
                      onPressed: () => setState(() => _isSaved = !_isSaved),
                      constraints: const BoxConstraints.tightFor(
                        width: 40,
                        height: 40,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        _isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: _isSaved ? AppColors.error : AppColors.inkNavy,
                        size: 21,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Text(
                      _formatTourDuration(tour.durationLabel),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tour.country.toUpperCase(),
                    style: AppTypography.label.copyWith(
                      color: AppColors.skyPrimary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(tour.title, style: AppTypography.heading3),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    tour.destination,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Divider(color: AppColors.borderSubtle, height: 1),
                  const SizedBox(height: AppSpacing.sm),
                  if (savings > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Text(
                        'Save ₹${fmt.format(savings)}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${fmt.format(tour.basePrice)}',
                        style: AppTypography.heading2.copyWith(fontSize: 25),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '₹${fmt.format(tour.originalPrice)}',
                          style: AppTypography.caption.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text('/ person', style: AppTypography.caption),
                      ),
                      const Spacer(),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.skyPrimary,
                          borderRadius: AppRadius.largeBorder,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.surface,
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
  }
}

String _formatTourDuration(String durationLabel) {
  final nights = RegExp(
    r'(\d+)\s*nights?',
    caseSensitive: false,
  ).firstMatch(durationLabel)?.group(1);
  final days = RegExp(
    r'(\d+)\s*days?',
    caseSensitive: false,
  ).firstMatch(durationLabel)?.group(1);
  if (nights != null && days != null) return '$days days · $nights nights';
  return durationLabel;
}

class _HotelCard extends StatelessWidget {
  const _HotelCard({required this.hotel, required this.onTap});

  final WebsiteHotel hotel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('en_IN');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GestureDetector(
        onTap: onTap,
        child: TravelSurfaceCard(
          padding: EdgeInsets.zero,
          showShadow: true,
          child: Row(
            children: [
              SizedBox(
                width: 116,
                height: 138,
                child: SmoothAssetImage(
                  assetPath: hotel.imagePath,
                  fit: BoxFit.cover,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(AppRadius.large),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.turquoiseTint,
                              borderRadius: AppRadius.smallBorder,
                            ),
                            child: Text(
                              hotel.tag,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.skyPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '★ ${hotel.rating}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hotel.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardHeading.copyWith(
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        hotel.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(fontSize: 10.5),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '₹${fmt.format(hotel.pricePerNight)}',
                            style: AppTypography.cardHeading.copyWith(
                              color: AppColors.inkNavy,
                            ),
                          ),
                          Text(
                            ' /night',
                            style: AppTypography.caption.copyWith(fontSize: 10),
                          ),
                          const Spacer(),
                          Text(
                            'Select Room ›',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.skyPrimary,
                              fontWeight: FontWeight.w800,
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
  }
}

class _BusCard extends StatelessWidget {
  const _BusCard({required this.bus, required this.onTap});

  final WebsiteBusRoute bus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TravelSurfaceCard(
        showShadow: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.turquoiseTint,
                    borderRadius: AppRadius.smallBorder,
                  ),
                  child: Icon(
                    Icons.directions_bus_rounded,
                    size: 18,
                    color: AppColors.skyPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bus.operatorName, style: AppTypography.cardHeading),
                      Text(bus.busType, style: AppTypography.caption),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successTint,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    '★ ${bus.rating}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bus.departureTime, style: AppTypography.heading3),
                    Text(bus.fromCity, style: AppTypography.caption),
                  ],
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(bus.duration, style: AppTypography.caption),
                      Divider(color: AppColors.borderSubtle),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(bus.arrivalTime, style: AppTypography.heading3),
                    Text(bus.toCity, style: AppTypography.caption),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (bus.hasLadiesSeat)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorTint,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Text(
                      'Verified Ladies Seats',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                const Spacer(),
                Text(
                  '₹${bus.price}',
                  style: AppTypography.heading3.copyWith(
                    color: AppColors.inkNavy,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppGradients.skyAction,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: Text(
                    'Select Seats',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TourItineraryScreen extends StatefulWidget {
  const _TourItineraryScreen({required this.tour});

  final WebsiteTourPackage tour;

  @override
  State<_TourItineraryScreen> createState() => _TourItineraryScreenState();
}

class _TourItineraryScreenState extends State<_TourItineraryScreen> {
  int _expandedDay = 0;
  bool _isSaved = false;

  Future<void> _choosePackage() async {
    final draft = await Navigator.of(context).push<TravelBookingDraft>(
      MaterialPageRoute(
        builder: (_) => _TourPackageOptionsScreen(tour: widget.tour),
      ),
    );
    if (!mounted || draft == null) return;
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('en_IN');
    final tour = widget.tour;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 72,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded),
          color: AppColors.inkNavy,
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your itinerary', style: AppTypography.cardHeading),
            const SizedBox(height: 2),
            Text(
              '${tour.destination} · ${tour.durationLabel}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _isSaved ? 'Remove from saved tours' : 'Save tour',
            onPressed: () => setState(() => _isSaved = !_isSaved),
            icon: Icon(
              _isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _isSaved ? AppColors.error : AppColors.inkNavy,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.md,
        ),
        children: [
          Text('Every day,\na new discovery.', style: AppTypography.display),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${tour.durationLabel}  ·  ${tour.destination}',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          ...List.generate(tour.itinerary.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _TourItineraryDayCard(
                index: index,
                itineraryText: tour.itinerary[index],
                imagePath: tour.imagePath,
                expanded: _expandedDay == index,
                onTap: () => setState(
                  () => _expandedDay = _expandedDay == index ? -1 : index,
                ),
              ),
            );
          }),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.successBg,
              borderRadius: AppRadius.largeBorder,
              border: Border.all(color: AppColors.successTint),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  size: 20,
                  color: AppColors.success,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Thoughtfully planned, with support whenever you need it.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.inkNavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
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
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('FROM · PER PERSON', style: AppTypography.caption),
                  const SizedBox(height: 2),
                  Text(
                    '₹${fmt.format(tour.basePrice)}',
                    style: AppTypography.heading2,
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _choosePackage,
                  iconAlignment: IconAlignment.end,
                  icon: Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Choose package'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.skyPrimary,
                    foregroundColor: AppColors.surface,
                    textStyle: AppTypography.button.copyWith(
                      color: AppColors.surface,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                      horizontal: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.largeBorder,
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

class _TourItineraryDayCard extends StatelessWidget {
  const _TourItineraryDayCard({
    required this.index,
    required this.itineraryText,
    required this.imagePath,
    required this.expanded,
    required this.onTap,
  });

  final int index;
  final String itineraryText;
  final String imagePath;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colonIndex = itineraryText.indexOf(':');
    final dayLabel = colonIndex > 0
        ? itineraryText.substring(0, colonIndex).trim()
        : 'Day ${index + 1}';
    final description = colonIndex > 0
        ? itineraryText.substring(colonIndex + 1).trim()
        : itineraryText.trim();
    final activities = description
        .split(RegExp(r'\s+—\s+|\s+&\s+|\s+via\s+', caseSensitive: false))
        .where((activity) => activity.trim().isNotEmpty)
        .toList();
    final title = activities.isEmpty ? description : activities.first.trim();
    final details = activities.length > 1
        ? activities.skip(1).toList()
        : activities;

    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeBorder,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.largeBorder,
            border: Border.all(
              color: expanded ? AppColors.figmaSkyTint : AppColors.borderSubtle,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.figmaSkyTint,
                      borderRadius: AppRadius.mediumBorder,
                    ),
                    child: Text(
                      dayLabel.toUpperCase(),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.deepOcean,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardHeading,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Tooltip(
                    message: expanded
                        ? 'Collapse $dayLabel'
                        : 'Expand $dayLabel',
                    child: Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: expanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: details.map((activity) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.xs,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 5),
                                          child: Icon(
                                            Icons.circle,
                                            size: 7,
                                            color: AppColors.skyPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            activity.trim(),
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  color: AppColors.inkNavy,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            if (index == 0) ...[
                              const SizedBox(width: AppSpacing.sm),
                              SizedBox(
                                width: 112,
                                height: 94,
                                child: SmoothAssetImage(
                                  assetPath: imagePath,
                                  fit: BoxFit.cover,
                                  borderRadius: AppRadius.mediumBorder,
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TourPackageOptionsScreen extends StatefulWidget {
  const _TourPackageOptionsScreen({required this.tour});

  final WebsiteTourPackage tour;

  @override
  State<_TourPackageOptionsScreen> createState() =>
      _TourPackageOptionsScreenState();
}

class _TourPackageOptionsScreenState extends State<_TourPackageOptionsScreen> {
  int _tierIndex = 1; // 0 = 3-Star, 1 = 4-Star, 2 = 5-Star

  static const _tiers = [
    ('3-Star Curated Stays', 0),
    ('4-Star Boutique Resorts', 4500),
    ('5-Star Luxury & Private Cab', 11000),
  ];

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('en_IN');
    final tour = widget.tour;
    final finalPrice = tour.basePrice + _tiers[_tierIndex].$2;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text('Choose your package', style: AppTypography.cardHeading),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.largeBorder,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: SmoothAssetImage(
                    assetPath: tour.imagePath,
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
                        tour.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardHeading,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${tour.durationLabel} · ${tour.destination}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('A stay that’s your style', style: AppTypography.heading2),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Choose the comfort level that suits your trip.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          ...List.generate(_tiers.length, (index) {
            final selected = _tierIndex == index;
            final price = tour.basePrice + _tiers[index].$2;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InkWell(
                onTap: () => setState(() => _tierIndex = index),
                borderRadius: AppRadius.largeBorder,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.largeBorder,
                    border: Border.all(
                      color: selected
                          ? AppColors.skyPrimary
                          : AppColors.borderSubtle,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: selected
                            ? AppColors.skyPrimary
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tiers[index].$1,
                              style: AppTypography.cardHeading,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              index == 0
                                  ? 'Comfortable stays and essential transfers'
                                  : index == 1
                                  ? 'Handpicked resorts with added comfort'
                                  : 'Premium stays with private cab',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text('₹${fmt.format(price)}', style: AppTypography.price),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.borderSubtle)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('TOTAL PER PERSON', style: AppTypography.caption),
                    const SizedBox(height: 2),
                    Text(
                      '₹${fmt.format(finalPrice)}',
                      style: AppTypography.heading2,
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    TravelBookingDraft(
                      kind: TravelBookingKind.tour,
                      title: tour.title,
                      subtitle: '${tour.destination} · ${tour.durationLabel}',
                      imageAsset: tour.imagePath,
                      totalAmount: finalPrice,
                      summaryLines: [
                        BookingSummaryLine(
                          label: 'Destination',
                          value: tour.destination,
                        ),
                        BookingSummaryLine(
                          label: 'Duration',
                          value: tour.durationLabel,
                        ),
                        BookingSummaryLine(
                          label: 'Stay tier',
                          value: _tiers[_tierIndex].$1,
                        ),
                        const BookingSummaryLine(
                          label: 'Travellers',
                          value: '1',
                        ),
                      ],
                      travellerCount: 1,
                      travelDate: DateTime.now(),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.skyPrimary,
                  foregroundColor: AppColors.surface,
                  textStyle: AppTypography.button.copyWith(
                    color: AppColors.surface,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.sm,
                    horizontal: AppSpacing.lg,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.largeBorder,
                  ),
                ),
                child: const Text('Book Package'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HotelDetailSheet extends StatelessWidget {
  const _HotelDetailSheet({required this.hotel});

  final WebsiteHotel hotel;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('en_IN');
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.72,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.indicatorInactive,
                borderRadius: AppRadius.pillBorder,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(hotel.name, style: AppTypography.heading2),
          Text(hotel.location, style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: hotel.amenities
                .map(
                  (a) => Chip(
                    label: Text(a, style: AppTypography.caption),
                    backgroundColor: AppColors.surfaceSubtle,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Available Rooms', style: AppTypography.cardHeading),
          const SizedBox(height: AppSpacing.sm),
          ...hotel.rooms.map(
            (room) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TravelSurfaceCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(room.name, style: AppTypography.cardHeading),
                          Text(room.bedInfo, style: AppTypography.caption),
                          Text(
                            room.perks,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${fmt.format(room.pricePerNight)}',
                          style: AppTypography.cardHeading,
                        ),
                        const SizedBox(height: 6),
                        FilledButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Reserved ${room.name} at ${hotel.name}!',
                                ),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.skyPrimary,
                          ),
                          child: const Text('Book'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live 2D Lower & Upper Deck Bus Seat Map matching `sd-travels-pied.vercel.app/buses`.
class _BusSeatMapSheet extends StatefulWidget {
  const _BusSeatMapSheet({required this.bus});

  final WebsiteBusRoute bus;

  @override
  State<_BusSeatMapSheet> createState() => _BusSeatMapSheetState();
}

class _BusSeatMapSheetState extends State<_BusSeatMapSheet> {
  bool _isUpperDeck = false;
  final Set<String> _selectedSeats = {};
  static const _bookedSeats = {'L2', 'L5', 'U3', 'U6'};
  static const _ladiesSeats = {'L3', 'L4', 'U4'};

  @override
  Widget build(BuildContext context) {
    final deckPrefix = _isUpperDeck ? 'U' : 'L';
    final total = _selectedSeats.length * widget.bus.price;

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.78,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.indicatorInactive,
              borderRadius: AppRadius.pillBorder,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.bus.operatorName, style: AppTypography.heading3),
                Text(
                  '${widget.bus.fromCity} → ${widget.bus.toCity} · ${widget.bus.departureTime}',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _FilterChipPill(
                      label: 'Lower Deck',
                      selected: !_isUpperDeck,
                      onTap: () => setState(() => _isUpperDeck = false),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _FilterChipPill(
                      label: 'Upper Deck',
                      selected: _isUpperDeck,
                      onTap: () => setState(() => _isUpperDeck = true),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 14,
                childAspectRatio: 1.6,
              ),
              itemCount: 9,
              itemBuilder: (context, idx) {
                final seatId = '$deckPrefix${idx + 1}';
                final isBooked = _bookedSeats.contains(seatId);
                final isLadies = _ladiesSeats.contains(seatId);
                final isSelected = _selectedSeats.contains(seatId);

                return GestureDetector(
                  onTap: isBooked
                      ? null
                      : () {
                          AppHelpers.hapticSelection();
                          setState(() {
                            if (isSelected) {
                              _selectedSeats.remove(seatId);
                            } else {
                              _selectedSeats.add(seatId);
                            }
                          });
                        },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.skyPrimary
                          : isBooked
                          ? AppColors.indicatorInactive
                          : isLadies
                          ? AppColors.errorTint
                          : AppColors.surfaceSubtle,
                      borderRadius: AppRadius.mediumBorder,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.skyPrimary
                            : isLadies
                            ? AppColors.error.withValues(alpha: 0.4)
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      isLadies ? '$seatId · Ladies' : seatId,
                      style: AppTypography.caption.copyWith(
                        color: isSelected
                            ? AppColors.surface
                            : isLadies
                            ? AppColors.error
                            : AppColors.inkNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                border: Border(top: BorderSide(color: AppColors.borderSubtle)),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedSeats.isEmpty
                            ? 'Tap seats to select'
                            : 'Seats: ${_selectedSeats.join(', ')}',
                        style: AppTypography.caption,
                      ),
                      Text('₹$total', style: AppTypography.heading2),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _selectedSeats.isEmpty
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Booked ${_selectedSeats.join(', ')} on ${widget.bus.operatorName}!',
                                ),
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.skyPrimary,
                      foregroundColor: AppColors.surface,
                    ),
                    child: const Text('Book Seats'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
