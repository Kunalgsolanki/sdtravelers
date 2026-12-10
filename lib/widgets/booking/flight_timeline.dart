import 'package:material_ui/material_ui.dart';

import '../../models/flight_booking_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// Detailed flight timeline used on booking review and confirmation screens.
class FlightTimeline extends StatelessWidget {
  const FlightTimeline({super.key, required this.flight, this.compact = false});

  final BookedFlightSnapshot flight;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final airlineColor =
        AppColors.airline[flight.flightNumber.substring(0, 2)] ??
        AppColors.skyPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Airline header
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: airlineColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  flight.flightNumber.substring(0, 2),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: airlineColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    flight.airline,
                    style: AppTypography.cardHeading.copyWith(
                      color: AppColors.inkNavy,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${flight.flightNumber}  ·  ${flight.aircraft}  ·  ${flight.cabinClass}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: flight.refundable.contains('Non')
                    ? AppColors.errorTint
                    : AppColors.successBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                flight.refundable,
                style: AppTypography.caption.copyWith(
                  color: flight.refundable.contains('Non')
                      ? AppColors.error
                      : AppColors.success,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Timeline row
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column: departure
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      flight.departureTime,
                      style: AppTypography.flightTime.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      flight.originCode,
                      style: AppTypography.cardHeading.copyWith(
                        color: AppColors.inkNavy,
                      ),
                    ),
                    Text(
                      flight.departure.replaceAll(
                        ' (${flight.originCode})',
                        '',
                      ),
                      style: AppTypography.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 4),
                      Text(
                        flight.departureTerminal,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.skyPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Center: duration + dot line
              SizedBox(
                width: 90,
                child: Column(
                  children: [
                    Text(
                      flight.duration,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const _Dot(),
                        Expanded(
                          child: Container(
                            height: 1.5,
                            color: AppColors.borderSubtle,
                          ),
                        ),
                        Icon(
                          Icons.flight_rounded,
                          size: 16,
                          color: AppColors.skyPrimary,
                        ),
                        Expanded(
                          child: Container(
                            height: 1.5,
                            color: AppColors.borderSubtle,
                          ),
                        ),
                        const _Dot(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: flight.stops == 0
                            ? AppColors.successBg
                            : AppColors.orangeTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        flight.stops == 0 ? 'Non-stop' : '${flight.stops} stop',
                        style: AppTypography.caption.copyWith(
                          color: flight.stops == 0
                              ? AppColors.success
                              : AppColors.warning,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Right column: arrival
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      flight.arrivalTime,
                      style: AppTypography.flightTime.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      flight.destinationCode,
                      style: AppTypography.cardHeading.copyWith(
                        color: AppColors.inkNavy,
                      ),
                    ),
                    Text(
                      flight.arrival.replaceAll(
                        ' (${flight.destinationCode})',
                        '',
                      ),
                      style: AppTypography.caption,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 4),
                      Text(
                        flight.arrivalTerminal,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.skyPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: AppColors.skyPrimary,
        shape: BoxShape.circle,
      ),
    );
  }
}
