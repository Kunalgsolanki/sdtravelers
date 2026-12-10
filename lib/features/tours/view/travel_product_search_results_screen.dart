import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/booking/travel_booking_components.dart';
import '../../buses/view/bus_search_results_screen.dart';
import '../../travel_booking/controller/travel_booking_controller.dart';
import '../controller/travel_product_search_controller.dart';
import '../models/tour_models.dart';

class TravelProductSearchResultsScreen extends StatefulWidget {
  const TravelProductSearchResultsScreen({super.key, required this.criteria});

  final TravelProductSearchCriteria criteria;

  @override
  State<TravelProductSearchResultsScreen> createState() =>
      _TravelProductSearchResultsScreenState();
}

class _TravelProductSearchResultsScreenState
    extends State<TravelProductSearchResultsScreen> {
  late final TravelProductSearchController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<TravelProductSearchController>()
        ? Get.find<TravelProductSearchController>()
        : _initController();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _controller.search(widget.criteria),
    );
  }

  TravelProductSearchController _initController() {
    TravelProductSearchBinding().dependencies();
    return Get.find<TravelProductSearchController>();
  }

  @override
  Widget build(BuildContext context) {
    final criteria = widget.criteria;
    if (criteria.kind == TravelBookingKind.bus) {
      return BusSearchResultsScreen(criteria: criteria);
    }

    final kindLabel = criteria.kind == TravelBookingKind.train
        ? 'TRAINS'
        : 'BUSES';

    return Obx(() {
      final results = _controller.visibleListings;
      final err = _controller.error.value;
      final loading = _controller.isLoading.value;

      return Scaffold(
        drawer: const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          title: Text(
            kindLabel,
            style: AppTypography.caption.copyWith(
              color: AppColors.deepTurquoise,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              '${criteria.origin} → ${criteria.destination}',
              style: AppTypography.heading2,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${DateFormat('EEE, d MMM yyyy').format(criteria.travelDate)}'
              '  ·  ${criteria.travelers} ${criteria.travelers == 1 ? 'passenger' : 'passengers'}'
              '${criteria.travelClass.isEmpty ? '' : '  ·  ${criteria.travelClass}'}',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${results.length} ${criteria.kind == TravelBookingKind.train ? 'trains' : 'buses'} available',
              style: AppTypography.sectionHeading,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (err != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 56),
                child: Text(err),
              )
            else if (loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 56),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 56),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 48,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text('No travel options found'),
                    Text('Try changing your route or journey date.'),
                  ],
                ),
              )
            else
              ...results.map(
                (listing) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: TravelBookingListingCard(
                    listing: listing,
                    onTap: () => _selectListing(context, listing),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  void _selectListing(BuildContext context, TravelSearchListing listing) {
    final criteria = widget.criteria;
    final total = listing.price * criteria.travelers;
    final draft = TravelBookingDraft(
      kind: criteria.kind,
      title: listing.title,
      subtitle: listing.subtitle,
      imageAsset: listing.imageAsset,
      totalAmount: total,
      travelDate: criteria.travelDate,
      travellerCount: criteria.travelers,
      bookingDetails: listing.details,
      summaryLines: [
        BookingSummaryLine(
          label: 'Journey date',
          value: DateFormat('d MMM yyyy').format(criteria.travelDate),
        ),
        BookingSummaryLine(label: 'Passengers', value: '${criteria.travelers}'),
        if (criteria.travelClass.isNotEmpty)
          BookingSummaryLine(
            label: 'Travel class',
            value: criteria.travelClass,
          ),
        BookingSummaryLine(
          label: '${criteria.travelers} × Rs ${listing.price}',
          value: 'Rs $total',
        ),
      ],
    );
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    Get.find<TravelBookingController>().startBooking(draft);
    Navigator.of(context).pushNamed(AppRoutes.bookingSelection);
  }
}
