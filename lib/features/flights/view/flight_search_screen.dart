import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../controller/flight_search_controller.dart';
import '../models/flight_models.dart';
import '../widgets/flight_widgets.dart';

class FlightSearchScreen extends StatelessWidget {
  const FlightSearchScreen({super.key});

  FlightSearchController _controller() {
    if (Get.isRegistered<FlightSearchController>()) {
      return Get.find<FlightSearchController>();
    }
    FlightSearchBinding().dependencies();
    return Get.find<FlightSearchController>();
  }

  Future<void> _selectCity(
    BuildContext context,
    FlightSearchController controller, {
    required bool isOrigin,
    required bool isSecondLeg,
  }) async {
    final city = await showModalBottomSheet<FlightCity>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const FlightCityPickerSheet(),
    );
    if (!context.mounted || city == null) return;
    controller.setCity(city: city, isOrigin: isOrigin, isSecondLeg: isSecondLeg);
  }

  Future<void> _selectDate(
    BuildContext context,
    FlightSearchController controller, {
    required bool isReturn,
    bool isSecondLeg = false,
  }) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isReturn
          ? (controller.returnDate.value ??
                controller.departureDate.value.add(const Duration(days: 1)))
          : isSecondLeg
          ? controller.secondDepartureDate.value
          : controller.departureDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (!context.mounted || selectedDate == null) return;
    controller.setDate(
      date: selectedDate,
      isReturn: isReturn,
      isSecondLeg: isSecondLeg,
    );
  }

  Future<void> _selectPassengers(
    BuildContext context,
    FlightSearchController controller,
  ) async {
    final selection = await showModalBottomSheet<(int, FlightCabinClass)>(
      context: context,
      showDragHandle: true,
      builder: (_) => FlightTravellerPickerSheet(
        initialCount: controller.passengers.value,
        initialCabinClass: controller.cabinClass.value,
      ),
    );
    if (!context.mounted || selection == null) return;
    controller.setPassengersAndCabin(selection.$1, selection.$2);
  }

  void _searchFlights(
    BuildContext context,
    FlightSearchController controller,
  ) {
    final criteria = controller.buildCriteria();
    Navigator.of(context).pushNamed(AppRoutes.flightResults, arguments: criteria);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller();

    return Scaffold(
      drawer: const AppSidebarDrawer(),
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'FLIGHTS · 1 OF 5',
          style: AppTypography.caption.copyWith(
            color: AppColors.deepTurquoise,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        actions: [
          const AppSidebarMenuButton(),
          PopupMenuButton<String>(
            tooltip: 'Flight options',
            onSelected: (value) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('$value is coming soon.')));
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'Flight status',
                child: Text('Flight status'),
              ),
              PopupMenuItem(
                value: 'Manage booking',
                child: Text('Manage booking'),
              ),
            ],
          ),
        ],
      ),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            Text('Where are we flying?', style: AppTypography.heading2),
            const SizedBox(height: AppSpacing.md),
            FlightTripTypeSelector(
              selected: controller.tripType.value,
              onSelected: controller.setTripType,
            ),
            const SizedBox(height: AppSpacing.md),
            _AirportPairRow(
              origin: controller.origin.value,
              destination: controller.destination.value,
              onSelectOrigin: () => _selectCity(
                context,
                controller,
                isOrigin: true,
                isSecondLeg: false,
              ),
              onSelectDestination: () => _selectCity(
                context,
                controller,
                isOrigin: false,
                isSecondLeg: false,
              ),
              onSwap: controller.swapCities,
            ),
            if (controller.tripType.value == FlightTripType.multiCity) ...[
              const SizedBox(height: AppSpacing.sm),
              _AirportPairRow(
                origin: controller.destination.value,
                destination: controller.secondDestination.value,
                onSelectOrigin: null,
                onSelectDestination: () => _selectCity(
                  context,
                  controller,
                  isOrigin: false,
                  isSecondLeg: true,
                ),
                onSwap: null,
                legLabel: 'FLIGHT 2',
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FlightDetailField(
                    label: 'DEPARTURE',
                    value: controller.formatSearchDate(
                      controller.departureDate.value,
                    ),
                    icon: Icons.calendar_month_outlined,
                    onTap: () => _selectDate(context, controller, isReturn: false),
                  ),
                ),
                if (controller.tripType.value != FlightTripType.multiCity) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FlightDetailField(
                      label: 'RETURN',
                      value:
                          controller.tripType.value == FlightTripType.roundTrip
                          ? controller.formatSearchDate(
                              controller.returnDate.value ??
                                  controller.departureDate.value.add(
                                    const Duration(days: 3),
                                  ),
                            )
                          : '+ Add return',
                      icon: Icons.calendar_month_outlined,
                      onTap: () {
                        if (controller.tripType.value !=
                            FlightTripType.roundTrip) {
                          controller.enableRoundTripReturn();
                        } else {
                          _selectDate(context, controller, isReturn: true);
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
            if (controller.tripType.value == FlightTripType.multiCity) ...[
              const SizedBox(height: AppSpacing.sm),
              FlightDetailField(
                label: 'FLIGHT 2 DEPARTURE',
                value: controller.formatSearchDate(
                  controller.secondDepartureDate.value,
                ),
                icon: Icons.calendar_month_outlined,
                onTap: () => _selectDate(
                  context,
                  controller,
                  isReturn: false,
                  isSecondLeg: true,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            FlightDetailField(
              label: 'TRAVELLERS & CABIN',
              value: controller.travellerSummary,
              icon: Icons.person_outline_rounded,
              onTap: () => _selectPassengers(context, controller),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Special fares', style: AppTypography.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: FlightFareType.values.map((fare) {
                  final selected = controller.fareType.value == fare;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: ChoiceChip(
                      label: Text(fare.label),
                      selected: selected,
                      onSelected: (_) => controller.setFareType(fare),
                      selectedColor: AppColors.primaryTurquoise.withValues(
                        alpha: 0.24,
                      ),
                      labelStyle: AppTypography.caption.copyWith(
                        color: AppColors.darkNavy,
                      ),
                      side: BorderSide.none,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FlightOptionTile(
              icon: Icons.receipt_long_outlined,
              title: 'Travelling for work?',
              description: 'Add GST details for eligible tax benefits',
              value: controller.gstDetails.value,
              onChanged: controller.setGstDetails,
            ),
            const SizedBox(height: AppSpacing.sm),
            FlightOptionTile(
              icon: Icons.event_available_outlined,
              title: 'Flexible plans? We get it.',
              description: 'Compare fares with lower cancellation fees.',
              value: controller.flexibleDates.value,
              onChanged: controller.setFlexibleDates,
              tinted: true,
            ),
            const SizedBox(height: AppSpacing.sm),
            FlightOptionTile(
              icon: Icons.shield_outlined,
              title: 'Add price protection',
              description: 'Price drops? Get the difference back.',
              value: controller.priceProtection.value,
              onChanged: controller.setPriceProtection,
              tinted: true,
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                key: const ValueKey('search-flights-button'),
                onPressed: () => _searchFlights(context, controller),
                icon: Icon(Icons.arrow_forward_rounded),
                label: const Text('Search flights'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepOrange,
                  foregroundColor: AppColors.darkNavy,
                  textStyle: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const FlightQuickActions(),
            const SizedBox(height: AppSpacing.md),
            const DestinationInspirationCard(),
            const SizedBox(height: AppSpacing.lg),
            const TravelSectionHeader(
              title: 'Offers for your journey',
              actionLabel: 'View all',
            ),
            const SizedBox(height: AppSpacing.sm),
            const FlightOfferPromos(),
            const SizedBox(height: AppSpacing.md),
            const IndiaDiscoveryCard(),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Text(
                'Secure booking  ·  24/7 travel support',
                style: AppTypography.caption,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AirportPairRow extends StatelessWidget {
  const _AirportPairRow({
    required this.origin,
    required this.destination,
    required this.onSelectOrigin,
    required this.onSelectDestination,
    required this.onSwap,
    this.legLabel,
  });

  final FlightCity origin;
  final FlightCity destination;
  final VoidCallback? onSelectOrigin;
  final VoidCallback onSelectDestination;
  final VoidCallback? onSwap;
  final String? legLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (legLabel != null) ...[
          Text(legLabel!, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.xs),
        ],
        Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: FlightAirportField(
                    label: 'FROM',
                    city: origin,
                    icon: Icons.flight_takeoff_rounded,
                    onTap: onSelectOrigin,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FlightAirportField(
                    label: 'TO',
                    city: destination,
                    icon: Icons.flight_land_rounded,
                    onTap: onSelectDestination,
                  ),
                ),
              ],
            ),
            if (onSwap != null)
              Material(
                color: AppColors.surface,
                shape: const CircleBorder(),
                elevation: 2,
                child: InkWell(
                  onTap: onSwap,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 30,
                    height: 30,
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      size: 19,
                      color: AppColors.deepTurquoise,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
