import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/travel_product_search.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_typography.dart';
import '../../theme/bus_booking_colors.dart';

class BusDetailBadge extends StatelessWidget {
  const BusDetailBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF063A39),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Color(0xFF7DF0D1),
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }
}

class BusRatingBadge extends StatelessWidget {
  const BusRatingBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F7F1),
        borderRadius: BorderRadius.circular(7),
      ),
      child: const Text(
        '★ 4.9',
        style: TextStyle(
          color: Color(0xFF008A72),
          fontWeight: FontWeight.w800,
          fontSize: 10,
        ),
      ),
    );
  }
}

class BusJourneyTimeCard extends StatelessWidget {
  const BusJourneyTimeCard({required this.listing, required this.criteria});

  final TravelSearchListing listing;
  final TravelProductSearchCriteria criteria;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM').format(criteria.travelDate);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _JourneyStop(
            time: listing.details['Departure']!,
            city: criteria.origin,
            date: date,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  listing.details['Duration']!,
                  style: TextStyle(color: Color(0xFF70809A), fontSize: 10),
                ),
                const SizedBox(height: 8),
                Container(height: 1, color: const Color(0xFF96D8F3)),
              ],
            ),
          ),
          _JourneyStop(
            time: listing.details['Arrival']!,
            city: criteria.destination,
            date: DateFormat('d MMM')
                .format(criteria.travelDate.add(const Duration(days: 1))),
          ),
        ],
      ),
    );
  }
}

class _JourneyStop extends StatelessWidget {
  const _JourneyStop({
    required this.time,
    required this.city,
    required this.date,
  });

  final String time;
  final String city;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(time, style: AppTypography.flightTime),
        const SizedBox(height: 4),
        Text(city, style: AppTypography.bodySmall),
        const SizedBox(height: 2),
        Text(date, style: AppTypography.caption),
      ],
    );
  }
}

class BusComfortTag extends StatelessWidget {
  const BusComfortTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 145,
      child: Row(
        children: [
          Icon(icon, size: 18, color: BusBookingColors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Color(0xFF43556E), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
