import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/flight_booking_models.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/booking/booking_stepper.dart';
import '../../../widgets/booking/fare_summary_card.dart';
import '../../../widgets/booking/flight_timeline.dart';
import '../../../widgets/travel_components.dart';
import '../controller/flight_booking_controller.dart';

/// Final review before payment — full summary + terms.
class FlightBookingReviewScreen extends StatelessWidget {
  const FlightBookingReviewScreen({super.key});

  FlightBookingController _bookingController() {
    if (Get.isRegistered<FlightBookingController>()) {
      return Get.find<FlightBookingController>();
    }
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  /// Converts an enum name like `premiumEconomy` or `premium_economy`
  /// into a display label like "Premium Economy".
  static String _cabinLabel(String? raw) {
    if (raw == null || raw.isEmpty) return 'Economy';
    final spaced = raw
        .replaceAll('_', ' ')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}');
    return spaced
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final p = _bookingController();

    return Obx(() {
      final flight = p.selectedFlight.value;

      if (flight == null) {
        return const Scaffold(
          body: Center(child: Text('No booking in progress')),
        );
      }

      final snapshot = BookedFlightSnapshot.fromOffer(
        flight,
        originCity: p.originCity.value,
        destinationCity: p.destinationCity.value,
        cabinClass: _cabinLabel(p.criteria.value?.cabinClass.name),
      );

      return Scaffold(
        drawer: const AppSidebarDrawer(),
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(gradient: AppGradients.pageBackground),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                FigmaDarkHeader(
                  kicker: 'BOOKING · REVIEW',
                  title: 'Review Your Booking',
                  onBack: () => Navigator.of(context).pop(),
                ),
                const BookingStepper(currentStep: 3),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    children: [
                      // Flight summary
                      _ReviewCard(
                        title: 'Flight Details',
                        icon: Icons.flight_rounded,
                        child: FlightTimeline(flight: snapshot, compact: true),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Travellers
                      _ReviewCard(
                        title: 'Travellers (${p.travellers.length})',
                        icon: Icons.people_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: p.travellers.indexed.map((
                            (int, TravellerDetails) pair,
                          ) {
                            final (i, t) = pair;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: AppColors.turquoiseTint,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${i + 1}',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.skyPrimary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      t.fullName.isNotEmpty
                                          ? t.fullName
                                          : 'Adult ${i + 1}',
                                      style: AppTypography.body.copyWith(
                                        color: AppColors.inkNavy,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(t.gender, style: AppTypography.caption),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Contact
                      _ReviewCard(
                        title: 'Contact Details',
                        icon: Icons.phone_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.contactDetails.value.maskedPhone,
                              style: AppTypography.body.copyWith(
                                color: AppColors.inkNavy,
                              ),
                            ),
                            Text(
                              p.contactDetails.value.maskedEmail,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Add-ons summary
                      _ReviewCard(
                        title: 'Add-ons',
                        icon: Icons.luggage_rounded,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _AddOnChip(
                              label: p.seatPreference.value.label,
                              icon: Icons.airline_seat_recline_normal_rounded,
                            ),
                            _AddOnChip(
                              label: p.mealPreference.value.label,
                              icon: Icons.restaurant_rounded,
                            ),
                            _AddOnChip(
                              label: p.baggagePreference.value.label,
                              icon: Icons.luggage_rounded,
                            ),
                            if (p.insuranceEnabled.value)
                              const _AddOnChip(
                                label: 'Trip Secure Insurance',
                                icon: Icons.health_and_safety_rounded,
                              ),
                            if (p.appliedCoupon.value != null)
                              _AddOnChip(
                                label: '${p.appliedCoupon.value!.code} applied',
                                icon: Icons.local_offer_rounded,
                                isSuccess: true,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Fare breakdown preview
                      _ReviewCard(
                        title: 'Fare Breakdown',
                        icon: Icons.receipt_long_rounded,
                        child: _FarePreview(breakdown: p.fareBreakdown),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Terms & Conditions
                      GestureDetector(
                        onTap: () => p.setTermsAccepted(!p.termsAccepted.value),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          children: [
                            Checkbox(
                              value: p.termsAccepted.value,
                              onChanged: (v) => p.setTermsAccepted(v ?? false),
                              activeColor: AppColors.skyPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'I agree to the SD Travelers Terms & Conditions, Privacy Policy and Cancellation Policy.',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.inkNavy,
                                ),
                              ),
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
          ctaLabel: 'Proceed to Payment',
          ctaEnabled: p.canProceedToPayment,
          onCta: () {
            p.enterPaymentStep();
            Navigator.of(context).pushNamed('/flights/payment');
          },
        ),
      );
    });
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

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
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.skyPrimary),
              const SizedBox(width: 6),
              Text(
                title,
                style: AppTypography.cardHeading.copyWith(
                  color: AppColors.inkNavy,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Divider(color: AppColors.borderSubtle, height: 1),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _AddOnChip extends StatelessWidget {
  const _AddOnChip({
    required this.label,
    required this.icon,
    this.isSuccess = false,
  });

  final String label;
  final IconData icon;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isSuccess ? AppColors.successBg : AppColors.figmaSkyTint,
        borderRadius: AppRadius.pillBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: isSuccess ? AppColors.success : AppColors.skyPrimary,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isSuccess ? AppColors.success : AppColors.skyPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FarePreview extends StatelessWidget {
  const _FarePreview({required this.breakdown});

  final FareBreakdown breakdown;

  static String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Row('Base Fare', breakdown.baseFare),
        _Row('Taxes & Surcharges', breakdown.taxes),
        if (breakdown.seats > 0) _Row('Seats', breakdown.seats),
        if (breakdown.meals > 0) _Row('Meals', breakdown.meals),
        if (breakdown.baggage > 0) _Row('Baggage', breakdown.baggage),
        if (breakdown.insurance > 0) _Row('Insurance', breakdown.insurance),
        if (breakdown.discount > 0)
          _Row('Coupon Discount', -breakdown.discount, isDiscount: true),
        Divider(color: AppColors.borderSubtle, height: 16),
        Row(
          children: [
            Text(
              'Total',
              style: AppTypography.cardHeading.copyWith(
                color: AppColors.inkNavy,
              ),
            ),
            const Spacer(),
            Text(
              _fmt(breakdown.total),
              style: AppTypography.price.copyWith(
                color: AppColors.inkNavy,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.isDiscount = false});

  final String label;
  final int value;
  final bool isDiscount;

  static String _fmt(int v) {
    final abs = v.abs();
    final str = abs.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return v < 0 ? '-₹$str' : '₹$str';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: AppTypography.bodySmall),
          const Spacer(),
          Text(
            _fmt(value),
            style: AppTypography.bodySmall.copyWith(
              color: isDiscount ? AppColors.success : AppColors.bodyText,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
