import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../configs/travel_search_config.dart';
import '../../../models/hotel_models.dart';
import '../../../models/travel_booking_draft.dart';
import '../../../models/travel_product_search.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/hotels/hotel_booking_landing_view.dart';
import '../../../widgets/travel_search/travel_search_branding.dart';
import '../../../widgets/travel_search/travel_search_form.dart';
import '../../../widgets/travel_search/travel_search_picker_sheets.dart';

class TravelProductSearchScreen extends StatefulWidget {
  const TravelProductSearchScreen({
    super.key,
    required this.product,
    this.initialDestination,
  });

  final TravelSearchProduct product;
  final String? initialDestination;

  @override
  State<TravelProductSearchScreen> createState() =>
      _TravelProductSearchScreenState();
}

class _TravelProductSearchScreenState extends State<TravelProductSearchScreen> {
  static const _hotelDestinations = <String>[
    'Goa',
    'Udaipur',
    'Jaipur',
    'Manali',
    'Mumbai',
    'Bengaluru',
  ];
  static const _busCities = <String>[
    'Ahmedabad',
    'Udaipur',
    'Mumbai',
    'Goa',
    'Delhi',
    'Jaipur',
  ];
  static const _trainStations = <String>[
    'Ahmedabad Junction',
    'Udaipur City',
    'Mumbai Central',
    'Goa Madgaon',
    'New Delhi',
    'Jaipur Junction',
  ];

  late DateTime _startDate;
  late DateTime _endDate;
  String _hotelDestination = 'Goa';
  String _origin = 'Ahmedabad';
  String _destination = 'Udaipur';
  int _rooms = 1;
  int _guests = 2;
  int _passengers = 1;
  String _travelClass = 'AC Sleeper';
  HotelPriceRange _hotelPriceRange = HotelPriceRange.any;

  bool get _isHotel => widget.product == TravelSearchProduct.hotels;
  bool get _isTrain => widget.product == TravelSearchProduct.trains;

  @override
  void initState() {
    super.initState();
    final today = DateUtils.dateOnly(DateTime.now());
    _startDate = today.add(const Duration(days: 1));
    _endDate = today.add(const Duration(days: 3));
    final initialDestination = widget.initialDestination?.trim();
    if (initialDestination != null && initialDestination.isNotEmpty) {
      _hotelDestination = initialDestination;
    }
    _travelClass = _isTrain ? 'Sleeper' : 'AC Sleeper';
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => TravelLocationPickerSheet(
        title: _isHotel
            ? 'Where are you staying?'
            : _isTrain
            ? (isOrigin ? 'From station' : 'To station')
            : (isOrigin ? 'Leaving from' : 'Travelling to'),
        locations: _isHotel
            ? _hotelDestinations
            : _isTrain
            ? _trainStations
            : _busCities,
      ),
    );
    if (!mounted || selected == null) return;
    setState(() {
      if (_isHotel) {
        _hotelDestination = selected;
      } else if (isOrigin) {
        _origin = selected;
      } else {
        _destination = selected;
      }
    });
  }

  Future<void> _pickDate({required bool isEndDate}) async {
    final firstDate = DateUtils.dateOnly(DateTime.now());
    final initialDate = isEndDate ? _endDate : _startDate;
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(firstDate) ? firstDate : initialDate,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
    );
    if (!mounted || selected == null) return;
    setState(() {
      if (isEndDate) {
        _endDate = selected.isAfter(_startDate)
            ? selected
            : _startDate.add(const Duration(days: 1));
      } else {
        _startDate = selected;
        if (!_endDate.isAfter(selected)) {
          _endDate = selected.add(const Duration(days: 1));
        }
      }
    });
  }

  Future<void> _pickGuests() async {
    final selection = await showModalBottomSheet<(int, int)>(
      context: context,
      showDragHandle: true,
      builder: (_) =>
          TravelGuestPickerSheet(initialRooms: _rooms, initialGuests: _guests),
    );
    if (!mounted || selection == null) return;
    setState(() {
      _rooms = selection.$1;
      _guests = selection.$2;
    });
  }

  Future<void> _pickPassengers() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (_) =>
          TravelPassengersPickerSheet(initialPassengers: _passengers),
    );
    if (!mounted || selected == null) return;
    setState(() => _passengers = selected);
  }

  Future<void> _pickTravelClass() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) =>
          TravelClassPickerSheet(isTrain: _isTrain, selected: _travelClass),
    );
    if (!mounted || selected == null) return;
    setState(() => _travelClass = selected);
  }

  Future<void> _pickPriceRange() async {
    final selected = await showModalBottomSheet<HotelPriceRange>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Price per night', style: AppTypography.sectionHeading),
              const SizedBox(height: AppSpacing.sm),
              RadioGroup<HotelPriceRange>(
                groupValue: _hotelPriceRange,
                onChanged: (value) {
                  if (value != null) Navigator.of(context).pop(value);
                },
                child: Column(
                  children: HotelPriceRange.values
                      .map(
                        (range) => RadioListTile<HotelPriceRange>(
                          value: range,
                          title: Text(range.label),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => _hotelPriceRange = selected);
  }

  void _swapCities() {
    setState(() {
      final origin = _origin;
      _origin = _destination;
      _destination = origin;
    });
  }

  void _search({String? overrideHotelDestination}) {
    if (_isHotel) {
      Navigator.of(context).pushNamed(
        AppRoutes.hotelResults,
        arguments: HotelSearchCriteria(
          destination: overrideHotelDestination ?? _hotelDestination,
          checkIn: _startDate,
          checkOut: _endDate,
          rooms: _rooms,
          guests: _guests,
          priceRange: _hotelPriceRange,
        ),
      );
      return;
    }

    if (_origin.trim().toLowerCase() == _destination.trim().toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose two different locations.')),
      );
      return;
    }

    Navigator.of(context).pushNamed(
      AppRoutes.travelSearchResults,
      arguments: TravelProductSearchCriteria(
        kind: _isTrain ? TravelBookingKind.train : TravelBookingKind.bus,
        origin: _origin,
        destination: _destination,
        travelDate: _startDate,
        travelers: _passengers,
        travelClass: _isTrain ? _travelClass : '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    if (_isHotel) {
      return Scaffold(
        drawer: const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.heroNavy,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          title: Text(
            'HOTELS & RESORTS',
            style: AppTypography.caption.copyWith(
              color: AppColors.skyBright,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          actions: const [AppSidebarMenuButton(color: Colors.white)],
        ),
        body: HotelBookingLandingView(
          destination: _hotelDestination,
          checkIn: _startDate,
          checkOut: _endDate,
          rooms: _rooms,
          guests: _guests,
          priceRange: _hotelPriceRange,
          onPickDestination: () => _pickLocation(isOrigin: false),
          onSelectQuickDestination: (city) =>
              setState(() => _hotelDestination = city),
          onPickCheckIn: () => _pickDate(isEndDate: false),
          onPickCheckOut: () => _pickDate(isEndDate: true),
          onPickGuests: _pickGuests,
          onPickPriceRange: _pickPriceRange,
          onSearch: _search,
          onOpenHotel: (hotel) => Navigator.of(context).pushNamed(
            AppRoutes.hotelDetails,
            arguments: HotelDetailsArguments(
              hotel: hotel,
              criteria: HotelSearchCriteria(
                destination: hotel.city,
                checkIn: _startDate,
                checkOut: _endDate,
                rooms: _rooms,
                guests: _guests,
                priceRange: _hotelPriceRange,
              ),
            ),
          ),
          onExploreAllStays: (city) => _search(overrideHotelDestination: city),
        ),
      );
    }

    return Scaffold(
      drawer: const AppSidebarDrawer(),
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          _isHotel ? 'Plan your stay' : product.pageTitle,
          style: AppTypography.caption.copyWith(
            color: AppColors.deepTurquoise,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.35,
          ),
        ),
        actions: const [AppSidebarMenuButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          TravelSearchHero(product: product),
          const SizedBox(height: AppSpacing.md),
          TravelSearchCard(
            product: product,
            startDate: _startDate,
            endDate: _endDate,
            hotelDestination: _hotelDestination,
            origin: _origin,
            destination: _destination,
            rooms: _rooms,
            guests: _guests,
            passengers: _passengers,
            travelClass: _travelClass,
            onPickHotelDestination: () => _pickLocation(isOrigin: false),
            onPickOrigin: () => _pickLocation(isOrigin: true),
            onPickDestination: () => _pickLocation(isOrigin: false),
            onPickStartDate: () => _pickDate(isEndDate: false),
            onPickEndDate: () => _pickDate(isEndDate: true),
            onPickGuests: _pickGuests,
            onPickPassengers: _pickPassengers,
            onPickTravelClass: _pickTravelClass,
            onSwapBusCities: _swapCities,
            onSearch: _search,
          ),
          const SizedBox(height: AppSpacing.lg),
          TravelSearchBenefits(product: product),
        ],
      ),
    );
  }
}
