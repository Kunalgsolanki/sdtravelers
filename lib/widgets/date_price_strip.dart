import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Reusable horizontal date + fare strip with a pinned calendar picker button.
///
/// Can be reused across Flights, Hotels, and Buses results screens.
class DatePriceStrip extends StatelessWidget {
  const DatePriceStrip({
    super.key,
    required this.selectedDate,
    required this.lowestPrice,
    required this.onDateSelected,
    required this.onCalendarTap,
    this.calendarButtonKey = const ValueKey('flight-results-calendar-button'),
    this.dayCount = 5,
    this.dailyStepFare = 180,
  });

  final DateTime selectedDate;
  final int? lowestPrice;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onCalendarTap;
  final Key calendarButtonKey;
  final int dayCount;
  final int dailyStepFare;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = selectedDate.isAfter(today)
        ? selectedDate.subtract(const Duration(days: 1))
        : today;

    return SizedBox(
      height: 74,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Material(
              color: AppColors.surface,
              borderRadius: AppRadius.mediumBorder,
              child: InkWell(
                key: calendarButtonKey,
                onTap: onCalendarTap,
                borderRadius: AppRadius.mediumBorder,
                child: SizedBox(
                  width: 58,
                  height: 74,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.skyPrimary,
                        size: 20,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Date',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.inkNavy,
                          fontWeight: FontWeight.w700,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              scrollDirection: Axis.horizontal,
              itemCount: dayCount,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final date = firstDate.add(Duration(days: index));
                final selected = DateUtils.isSameDay(date, selectedDate);
                final fareOffset = DateUtils.dateOnly(date)
                    .difference(DateUtils.dateOnly(selectedDate))
                    .inDays;
                final fare = lowestPrice == null
                    ? '—'
                    : '₹${NumberFormat.decimalPattern('en_IN').format(lowestPrice! + fareOffset.abs() * dailyStepFare)}';

                return Material(
                  color: selected
                      ? AppColors.primaryTurquoise.withValues(alpha: 0.22)
                      : AppColors.surface,
                  borderRadius: AppRadius.mediumBorder,
                  child: InkWell(
                    onTap: () => onDateSelected(date),
                    borderRadius: AppRadius.mediumBorder,
                    child: SizedBox(
                      width: 82,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('EEE').format(date),
                              style: AppTypography.caption.copyWith(
                                fontSize: 9,
                              ),
                            ),
                            Text(
                              DateFormat('d MMM').format(date),
                              style: AppTypography.caption.copyWith(
                                color: AppColors.darkNavy,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              fare,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.deepTurquoise,
                                fontSize: 9,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
