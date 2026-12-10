import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_typography.dart';
import '../../../theme/bus_booking_colors.dart';
import '../../../widgets/bus/bus_booking_components.dart';
import '../../../widgets/bus/bus_listing_card.dart';
import '../controller/bus_search_controller.dart';
import '../models/bus_models.dart';
import 'bus_coach_details_screen.dart';

class BusSearchResultsScreen extends StatefulWidget {
  const BusSearchResultsScreen({super.key, required this.criteria});

  final TravelProductSearchCriteria criteria;

  @override
  State<BusSearchResultsScreen> createState() => _BusSearchResultsScreenState();
}

class _BusSearchResultsScreenState extends State<BusSearchResultsScreen> {
  BusSearchController _controller() {
    if (!Get.isRegistered<BusSearchController>()) {
      BusBinding().dependencies();
    }
    return Get.find<BusSearchController>();
  }

  @override
  Widget build(BuildContext context) {
    final provider = _controller();
    final date = DateFormat('EEE, d MMM').format(widget.criteria.travelDate);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: BusBookingColors.navy,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: BusBookingColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              BusPageHeader(
                title:
                    '${widget.criteria.origin} → ${widget.criteria.destination}',
                subtitle:
                    '$date · ${widget.criteria.travelers} '
                    '${widget.criteria.travelers == 1 ? 'passenger' : 'passengers'}',
              ),
              Expanded(
                child: Obx(() {
                  final listings = provider.visibleListings;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: BusBookingColors.paleBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.local_offer_outlined,
                              color: BusBookingColors.blue,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                '15% OFF on Royal Coaches',
                                style: TextStyle(
                                  color: BusBookingColors.blue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Text(
                              'SDBUS15',
                              style: AppTypography.caption.copyWith(
                                color: BusBookingColors.blue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _BusFilterChip(
                            label: 'Top rated',
                            selected: provider.sort.value == 'Top rated',
                            onTap: () => provider.setSort('Top rated'),
                          ),
                          const SizedBox(width: 8),
                          _BusFilterChip(
                            label: 'Lowest price',
                            selected: provider.sort.value == 'Lowest price',
                            onTap: () => provider.setSort('Lowest price'),
                          ),
                          const SizedBox(width: 8),
                          _BusFilterChip(
                            label: 'Filters',
                            selected: provider.acOnly.value,
                            onTap: _showFilters,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            '${listings.length} coaches available',
                            style: AppTypography.caption,
                          ),
                          const Spacer(),
                          Text('Prices per person', style: AppTypography.caption),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (provider.error.value != null)
                        Text(provider.error.value!)
                      else if (provider.isLoading.value)
                        const Center(child: CircularProgressIndicator())
                      else
                        ...listings.map(
                          (listing) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: BusListingCard(
                              listing: listing,
                              criteria: widget.criteria,
                              onTap: () => _openCoach(listing),
                            ),
                          ),
                        ),
                      if (!provider.isLoading.value &&
                          provider.error.value == null &&
                          listings.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Text('No coaches match these filters.'),
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showFilters() async {
    final provider = _controller();
    final selected = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bus filters', style: AppTypography.sectionHeading),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('A/C coaches only'),
                value: provider.acOnly.value,
                onChanged: (value) => Navigator.of(context).pop(value),
                activeTrackColor: BusBookingColors.blue,
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(provider.acOnly.value),
                  child: const Text('Apply filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    provider.setAcOnly(selected);
  }

  void _openCoach(TravelSearchListing listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BusCoachDetailsScreen(listing: listing, criteria: widget.criteria),
      ),
    );
  }
}

class _BusFilterChip extends StatelessWidget {
  const _BusFilterChip({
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
      child: SizedBox(
        height: 34,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            backgroundColor: selected ? BusBookingColors.navy : Colors.white,
            foregroundColor: selected ? Colors.white : const Color(0xFF60728B),
            textStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            shape: const StadiumBorder(),
          ),
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
