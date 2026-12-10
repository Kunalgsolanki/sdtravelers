import 'package:material_ui/material_ui.dart';

import '../../models/travel_product_search.dart';
import '../../theme/bus_booking_colors.dart';
import '../scroll_reveal.dart';

class BusListingCard extends StatelessWidget {
  const BusListingCard({
    required this.listing,
    required this.criteria,
    required this.onTap,
  });

  final TravelSearchListing listing;
  final TravelProductSearchCriteria criteria;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final departure = listing.details['Departure']!;
    final arrival = listing.details['Arrival']!;
    return ScrollReveal(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: listing.id == 'bus-sd-royal'
                    ? const Color(0xFF75CFFF)
                    : const Color(0xFFDCE6EF),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        listing.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: BusBookingColors.navy,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F7F1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '★ ${listing.details['Rating']}',
                        style: TextStyle(
                          color: Color(0xFF008A72),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  listing.details['Bus type']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Color(0xFF71829A), fontSize: 10),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _BusTimeBlock(
                      time: departure,
                      city: criteria.origin,
                      align: CrossAxisAlignment.start,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          children: [
                            Text(
                              listing.details['Duration']!,
                              style: TextStyle(
                                color: Color(0xFF72829B),
                                fontSize: 9,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              height: 1,
                              color: const Color(0xFFCAD8E5),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _BusTimeBlock(
                      time: arrival,
                      city: criteria.destination,
                      align: CrossAxisAlignment.start,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${listing.price}',
                          style: TextStyle(
                            color: BusBookingColors.navy,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${listing.details['Available seats']} seats',
                          style: TextStyle(
                            color: Color(0xFF008A72),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'View seats →',
                          style: TextStyle(
                            color: BusBookingColors.blue,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BusTimeBlock extends StatelessWidget {
  const _BusTimeBlock({
    required this.time,
    required this.city,
    required this.align,
  });

  final String time;
  final String city;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          time,
          style: TextStyle(
            color: BusBookingColors.navy,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(city, style: TextStyle(color: Color(0xFF71829A), fontSize: 9)),
      ],
    );
  }
}
