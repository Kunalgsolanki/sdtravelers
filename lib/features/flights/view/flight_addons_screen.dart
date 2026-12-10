import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/booking/addons_section.dart';
import '../../../widgets/booking/booking_stepper.dart';
import '../../../widgets/booking/coupon_section.dart';
import '../../../widgets/booking/fare_summary_card.dart';
import '../../../widgets/travel_components.dart';
import '../controller/flight_booking_controller.dart';

/// Step 3 — seats, meals, baggage, insurance, coupons.
class FlightAddonsScreen extends StatelessWidget {
  const FlightAddonsScreen({super.key});

  FlightBookingController _bookingController() {
    if (Get.isRegistered<FlightBookingController>()) {
      return Get.find<FlightBookingController>();
    }
    FlightBookingBinding().dependencies();
    return Get.find<FlightBookingController>();
  }

  @override
  Widget build(BuildContext context) {
    final p = _bookingController();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.pageBackground),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              FigmaDarkHeader(
                kicker: 'BOOKING · STEP 3 OF 4',
                title: 'Seats, Meals & Baggage',
                onBack: () => Navigator.of(context).pop(),
              ),
              const BookingStepper(currentStep: 2),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xl,
                  ),
                  children: const [
                    AddonsSection(),
                    SizedBox(height: AppSpacing.sm),
                    CouponSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => FareSummaryCard(
          breakdown: p.fareBreakdown,
          ctaLabel: 'Review Booking',
          onCta: () => Navigator.of(context).pushNamed('/flights/review'),
        ),
      ),
    );
  }
}
