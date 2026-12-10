import 'package:material_ui/material_ui.dart';

import '../../configs/travel_search_config.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class TravelSearchCard extends StatelessWidget {
  const TravelSearchCard({
    super.key,
    required this.product,
    required this.startDate,
    required this.endDate,
    required this.hotelDestination,
    required this.origin,
    required this.destination,
    required this.rooms,
    required this.guests,
    required this.passengers,
    required this.travelClass,
    required this.onPickHotelDestination,
    required this.onPickOrigin,
    required this.onPickDestination,
    required this.onPickStartDate,
    required this.onPickEndDate,
    required this.onPickGuests,
    required this.onPickPassengers,
    required this.onPickTravelClass,
    required this.onSwapBusCities,
    required this.onSearch,
  });

  final TravelSearchProduct product;
  final DateTime startDate;
  final DateTime endDate;
  final String hotelDestination;
  final String origin;
  final String destination;
  final int rooms;
  final int guests;
  final int passengers;
  final String travelClass;
  final VoidCallback onPickHotelDestination;
  final VoidCallback onPickOrigin;
  final VoidCallback onPickDestination;
  final VoidCallback onPickStartDate;
  final VoidCallback onPickEndDate;
  final VoidCallback onPickGuests;
  final VoidCallback onPickPassengers;
  final VoidCallback onPickTravelClass;
  final VoidCallback onSwapBusCities;
  final VoidCallback onSearch;

  bool get _isHotel => product == TravelSearchProduct.hotels;
  bool get _isTrain => product == TravelSearchProduct.trains;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12061C37),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          if (_isHotel)
            TravelSearchField(
              label: 'CITY, HOTEL OR AREA',
              value: hotelDestination,
              detail: 'Popular stays and verified properties',
              icon: Icons.location_on_outlined,
              onTap: onPickHotelDestination,
            )
          else
            Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TravelSearchField(
                        label: _isTrain ? 'FROM STATION' : 'FROM CITY',
                        value: origin,
                        icon: Icons.trip_origin_rounded,
                        onTap: onPickOrigin,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TravelSearchField(
                        label: _isTrain ? 'TO STATION' : 'TO DESTINATION',
                        value: destination,
                        icon: Icons.location_on_outlined,
                        onTap: onPickDestination,
                      ),
                    ),
                  ],
                ),
                Material(
                  color: AppColors.surface,
                  elevation: 2,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Swap cities',
                    onPressed: onSwapBusCities,
                    icon: Icon(
                      Icons.swap_horiz_rounded,
                      color: AppColors.deepTurquoise,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TravelSearchField(
                  label: _isHotel ? 'CHECK-IN' : 'JOURNEY DATE',
                  value: _formatDate(startDate),
                  icon: Icons.calendar_month_outlined,
                  onTap: onPickStartDate,
                ),
              ),
              if (_isHotel || _isTrain) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TravelSearchField(
                    label: _isHotel ? 'CHECK-OUT' : 'TRAVEL CLASS',
                    value: _isHotel ? _formatDate(endDate) : travelClass,
                    icon: _isHotel
                        ? Icons.calendar_month_outlined
                        : Icons.airline_seat_recline_normal_rounded,
                    onTap: _isHotel ? onPickEndDate : onPickTravelClass,
                  ),
                ),
              ],
            ],
          ),
          if (_isHotel) ...[
            const SizedBox(height: AppSpacing.sm),
            TravelSearchField(
              label: 'ROOMS AND GUESTS',
              value:
                  '$rooms ${rooms == 1 ? 'Room' : 'Rooms'}  |  $guests ${guests == 1 ? 'Guest' : 'Guests'}',
              icon: Icons.people_outline_rounded,
              onTap: onPickGuests,
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.sm),
            TravelSearchField(
              label: 'PASSENGERS',
              value:
                  '$passengers ${passengers == 1 ? 'Passenger' : 'Passengers'}',
              icon: Icons.people_outline_rounded,
              onTap: onPickPassengers,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              key: ValueKey('search-${product.name}-button'),
              onPressed: onSearch,
              icon: Icon(Icons.search_rounded),
              label: Text(
                _isHotel
                    ? 'Search hotels'
                    : _isTrain
                    ? 'Search trains'
                    : 'Find buses',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepTurquoise,
                foregroundColor: AppColors.surface,
                textStyle: _isHotel
                    ? AppTypography.button.copyWith(color: AppColors.surface)
                    : AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.largeBorder,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TravelSearchField extends StatelessWidget {
  const TravelSearchField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.detail,
  });

  final String label;
  final String value;
  final String? detail;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: AppRadius.mediumBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mediumBorder,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderSubtle),
            borderRadius: AppRadius.mediumBorder,
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.deepTurquoise),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.label.copyWith(fontSize: 9),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption,
                      ),
                  ],
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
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
