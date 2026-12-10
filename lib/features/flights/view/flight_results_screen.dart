import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../travel_booking/controller/travel_booking_controller.dart';
import '../../travel_booking/models/travel_booking_models.dart';
import '../controller/flight_booking_controller.dart';
import '../controller/flight_search_controller.dart';
import '../models/flight_models.dart';
import '../widgets/flight_widgets.dart';

class FlightResultsScreen extends StatefulWidget {
  const FlightResultsScreen({super.key, required this.criteria});

  final FlightSearchCriteria criteria;

  @override
  State<FlightResultsScreen> createState() => _FlightResultsScreenState();
}

class _FlightResultsScreenState extends State<FlightResultsScreen> {
  late final FlightSearchController _searchController;
  late final FlightBookingController _bookingController;

  @override
  void initState() {
    super.initState();
    _searchController = Get.isRegistered<FlightSearchController>()
        ? Get.find<FlightSearchController>()
        : (FlightSearchBinding()..dependencies()).letOrFind();
    _bookingController = Get.isRegistered<FlightBookingController>()
        ? Get.find<FlightBookingController>()
        : (FlightBookingBinding()..dependencies()).letOrFindBooking();

    _searchController.syncResultsFromCriteria(widget.criteria);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchController.loadFlightsFor(widget.criteria);
      }
    });
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _searchController.resultsDate.value;
    final initial = current.isBefore(today) ? today : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      _searchController.setResultsDate(picked);
    }
  }

  Future<void> _showFilters() async {
    final routeFlights = _searchController.allRouteFlightsFor(widget.criteria);
    final result = await showModalBottomSheet<FlightFilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FlightRefineSheet(
        initialFilters: _searchController.filters.value,
        routeFlights: routeFlights,
      ),
    );
    if (result != null && mounted) {
      _searchController.applyFilters(result);
    }
  }

  Future<void> _selectFlight(FlightOffer flight) async {
    await _bookingController.startBooking(
      flight: flight,
      searchCriteria: widget.criteria,
      travelDate: _searchController.resultsDate.value,
    );

    if (!mounted) return;

    final segment = widget.criteria.firstSegment;
    final fare = _bookingController.totalAmount;
    final draft = TravelBookingDraft(
      kind: TravelBookingKind.flight,
      title: '${flight.airline} ${flight.flightNumber}',
      subtitle:
          '${segment.origin.name} to ${segment.destination.name} · '
          '${widget.criteria.cabinClass.label}',
      imageAsset: '',
      totalAmount: fare,
      travelDate: _searchController.resultsDate.value,
      travellerCount: widget.criteria.passengers,
      bookingDetails: {
        'Trip type': widget.criteria.tripType.label,
        'Departure': flight.departureTime,
        'Arrival': flight.arrivalTime,
        'Duration': flight.duration,
        'Stops': flight.stopLabel,
        'Travel class': widget.criteria.cabinClass.label,
      },
      summaryLines: [
        BookingSummaryLine(
          label: 'Route',
          value: '${segment.origin.code} → ${segment.destination.code}',
        ),
        BookingSummaryLine(
          label: 'Departure date',
          value: _searchController.formatOfferDate(
            _searchController.resultsDate.value,
          ),
        ),
        if (widget.criteria.returnDate != null)
          BookingSummaryLine(
            label: 'Return date',
            value: _searchController.formatOfferDate(
              widget.criteria.returnDate!,
            ),
          ),
        BookingSummaryLine(
          label: 'Passengers',
          value: '${widget.criteria.passengers}',
        ),
      ],
    );
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    Get.find<TravelBookingController>().startBooking(draft);
    Navigator.of(context).pushNamed(AppRoutes.bookingSelection);
  }

  @override
  Widget build(BuildContext context) {
    final segment = widget.criteria.firstSegment;

    return Scaffold(
      drawer: const AppSidebarDrawer(),
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.pageBackground),
        child: SafeArea(
          bottom: false,
          child: Obx(() {
            final visibleFlights =
                _searchController.visibleFlightsFor(widget.criteria);
            final lowestFare = _searchController.lowestFareFor(widget.criteria);
            final dateLabel = _searchController.formatOfferDate(
              _searchController.resultsDate.value,
            );
            final filters = _searchController.filters.value;

            return Column(
              children: [
                FigmaDarkHeader(
                  kicker: 'FLIGHTS · ${visibleFlights.length} OPTIONS',
                  title: '${segment.origin.name} → ${segment.destination.name}',
                  onBack: () => Navigator.of(context).pop(),
                  onMore: _showFilters,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppSidebarMenuButton(color: Colors.white),
                      IconButton(
                        tooltip: 'Flight filters',
                        onPressed: _showFilters,
                        icon: Icon(
                          Icons.tune_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      bottom: AppSpacing.xl,
                    ),
                    children: [
                      DatePriceStrip(
                        selectedDate: _searchController.resultsDate.value,
                        lowestPrice: lowestFare,
                        onDateSelected: _searchController.setResultsDate,
                        onCalendarTap: _pickDate,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${visibleFlights.length} flights found  ·  '
                                '${segment.origin.code} → ${segment.destination.code}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Price alert enabled for this route',
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Price alert',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.skyPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.notifications_active_outlined,
                                    size: 15,
                                    color: AppColors.skyPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FlightSortBar(
                        selected: _searchController.sortOption.value,
                        nonStopOnly: filters.stops == FlightStopFilter.nonStop,
                        activeFilterCount: filters.activeCount,
                        onSortChanged: _searchController.setSortOption,
                        onNonStopChanged: _searchController.setNonStopOnly,
                        onFilterTap: _showFilters,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (visibleFlights.isEmpty)
                        EmptyStateView(
                          icon: Icons.flight_outlined,
                          title: 'No flights found',
                          subtitle:
                              _searchController.searchError.value ??
                              (_searchController.isLoadingResults.value
                                  ? 'Loading available flights...'
                                  : 'There are no flights from ${segment.origin.name} '
                                        'to ${segment.destination.name}. '
                                        'Try another route.'),
                        )
                      else
                        ...visibleFlights.indexed.map(((int, FlightOffer) pair) {
                          final (index, flight) = pair;
                          final routeDelay = Duration(
                            milliseconds: (45 * index).clamp(0, 270) + 220,
                          );
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              0,
                              AppSpacing.md,
                              AppSpacing.sm,
                            ),
                            child: FlightCardEntrance(
                              index: index,
                              child: FlightOfferCard(
                                offer: flight,
                                departureDateLabel: dateLabel,
                                cabinLabel: widget.criteria.cabinClass.label,
                                originCity: segment.origin.name,
                                destinationCity: segment.destination.name,
                                routeAnimDelay: routeDelay,
                                onSelect: () => _selectFlight(flight),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: PressLiftCard(
            onTap: _showFilters,
            borderRadius: AppRadius.largeBorder,
            child: Container(
              height: 50,
              decoration: BoxDecoration(gradient: AppGradients.skyAction),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Sort & filter',
                    style: AppTypography.button.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.surface,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension _BindingLookupX on Bindings {
  FlightSearchController letOrFind() => Get.find<FlightSearchController>();
  FlightBookingController letOrFindBooking() =>
      Get.find<FlightBookingController>();
}
