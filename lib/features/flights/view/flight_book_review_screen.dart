import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/booking/booking_stepper.dart';
import '../../../widgets/booking/fare_summary_card.dart';
import '../../../widgets/booking/flight_timeline.dart';
import '../../../widgets/press_lift_card.dart';
import '../../../widgets/travel_components.dart';
import '../controller/flight_booking_controller.dart';
import '../models/flight_models.dart';

/// Step 1 of the booking flow — flight review + fare tier selector.
class FlightBookReviewScreen extends StatelessWidget {
  const FlightBookReviewScreen({super.key});

  FlightBookingController _bookingController() {
    if (Get.isRegistered<FlightBookingController>()) {
      return Get.find<FlightBookingController>();
    }
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  static String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    final p = _bookingController();

    return Obx(() {
      final flight = p.selectedFlight.value;
      if (flight == null) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: AppGradients.pageBackground),
            child: const SafeArea(child: Center(child: Text('No flight selected'))),
          ),
        );
      }

      final snapshot = BookedFlightSnapshot.fromOffer(
        flight,
        originCity: p.originCity.value,
        destinationCity: p.destinationCity.value,
        cabinClass: p.criteria.value?.cabinClass.label ?? 'Economy',
      );

      return Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(gradient: AppGradients.pageBackground),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                FigmaDarkHeader(
                  kicker: 'BOOKING · STEP 1 OF 4',
                  title: 'Complete Your Booking',
                  onBack: () => Navigator.of(context).pop(),
                ),
                const BookingStepper(currentStep: 0),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    children: [
                      _SectionCard(child: FlightTimeline(flight: snapshot)),
                      const SizedBox(height: AppSpacing.sm),
                      const _InfoRow(
                        icon: Icons.luggage_outlined,
                        text:
                            '7kg cabin baggage · 15kg check-in · Up to 1 adult',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Get more benefits by upgrading your fare',
                        style: AppTypography.cardHeading.copyWith(
                          color: AppColors.inkNavy,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: FareTier.values.map((tier) {
                          final selected = p.selectedFare.value == tier;
                          final price = flight.price + tier.extraPerPax;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: PressLiftCard(
                                onTap: () => p.selectFareTier(tier),
                                borderRadius: AppRadius.largeBorder,
                                color: selected
                                    ? AppColors.heroNavy
                                    : AppColors.surface,
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (selected)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.skyPrimary,
                                            borderRadius: AppRadius.pillBorder,
                                          ),
                                          child: Text(
                                            'SELECTED',
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        )
                                      else
                                        const SizedBox(height: 20),
                                      const SizedBox(height: 6),
                                      Text(
                                        tier.title,
                                        style: AppTypography.caption.copyWith(
                                          color: selected
                                              ? Colors.white70
                                              : AppColors.textMuted,
                                          fontSize: 10,
                                        ),
                                      ),
                                      Text(
                                        _fmt(price),
                                        style: AppTypography.price.copyWith(
                                          color: selected
                                              ? Colors.white
                                              : AppColors.inkNavy,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        tier.summary,
                                        style: AppTypography.caption.copyWith(
                                          color: selected
                                              ? Colors.white60
                                              : AppColors.textMuted,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _SectionCard(
                        title: 'Cancellation Policy',
                        child: Row(
                          children: [
                            Expanded(
                              child: _PolicyCol(
                                label: 'Cancellation Penalty',
                                value: '₹3,180 up to 2h prior',
                                color: AppColors.warning,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              color: AppColors.borderSubtle,
                            ),
                            Expanded(
                              child: _PolicyCol(
                                label: 'Policy',
                                value: 'Non-Refundable',
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const _SectionCard(
                        title: 'Important Information',
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.info_outline_rounded,
                              text:
                                  'Check-in: Up to 15 kg check-in baggage. Boarding pass required.',
                            ),
                            _InfoRow(
                              icon: Icons.info_outline_rounded,
                              text:
                                  'Boarding: Arrive at the boarding gate at least 25 minutes prior to departure.',
                            ),
                            _InfoRow(
                              icon: Icons.info_outline_rounded,
                              text:
                                  'ID: Carry original government-issued photo ID for all passengers.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: FareSummaryCard(
          breakdown: p.fareBreakdown,
          ctaLabel: 'Continue to Travellers',
          onCta: () => Navigator.of(context).pushNamed('/flights/travellers'),
        ),
      );
    });
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: AppTypography.cardHeading.copyWith(
                color: AppColors.inkNavy,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: AppTypography.caption)),
        ],
      ),
    );
  }
}

class _PolicyCol extends StatelessWidget {
  const _PolicyCol({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
