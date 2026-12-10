import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/flights/controller/flight_booking_controller.dart';
import '../../models/flight_booking_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Coupon code entry + available coupon chips.
class CouponSection extends StatefulWidget {
  const CouponSection({super.key});

  @override
  State<CouponSection> createState() => _CouponSectionState();
}

class _CouponSectionState extends State<CouponSection> {
  late final TextEditingController _ctrl;
  late final FlightBookingController _bookingController;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController();
    _bookingController = Get.isRegistered<FlightBookingController>()
        ? Get.find<FlightBookingController>()
        : (FlightBookingBinding()..dependencies()).letFind();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final p = _bookingController;
      final applied = p.appliedCoupon.value;
      final error = p.couponError.value;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(
                    Icons.local_offer_rounded,
                    size: 18,
                    color: AppColors.skyPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      applied != null
                          ? '${applied.code} applied · Save ₹${applied.calculateDiscount(p.fareBreakdown.baseFare + p.fareBreakdown.taxes)}'
                          : 'Coupons & Offers',
                      style: AppTypography.cardHeading.copyWith(
                        color: applied != null
                            ? AppColors.success
                            : AppColors.inkNavy,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),

          if (_expanded) ...[
            Divider(color: AppColors.borderSubtle, height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Applied coupon state
                  if (applied != null)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: AppRadius.mediumBorder,
                        border: Border.all(color: AppColors.success),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.success,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              applied.description,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              _bookingController.removeCoupon();
                              _ctrl.clear();
                            },
                            child: Text(
                              'Remove',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Input row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          textCapitalization: TextCapitalization.characters,
                          style: AppTypography.body.copyWith(
                            color: AppColors.inkNavy,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter coupon code',
                            hintStyle: AppTypography.body.copyWith(
                              color: AppColors.textMuted,
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: AppRadius.mediumBorder,
                              borderSide: BorderSide(
                                color: AppColors.borderSubtle,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppRadius.mediumBorder,
                              borderSide: BorderSide(
                                color: AppColors.borderSubtle,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppRadius.mediumBorder,
                              borderSide: BorderSide(
                                color: AppColors.skyPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          _bookingController.applyCouponCode(_ctrl.text);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skyPrimary,
                            borderRadius: AppRadius.mediumBorder,
                          ),
                          child: Text(
                            'Apply',
                            style: AppTypography.button.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      error,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Available Offers',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkNavy,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Coupon chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: BookingCoupon.available.map((c) {
                      final isApplied = applied?.code == c.code;
                      return GestureDetector(
                        onTap: () {
                          _ctrl.text = c.code;
                          _bookingController.applyCouponCode(c.code);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isApplied
                                ? AppColors.successBg
                                : AppColors.figmaSkyTint,
                            borderRadius: AppRadius.pillBorder,
                            border: Border.all(
                              color: isApplied
                                  ? AppColors.success
                                  : AppColors.skyPrimary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                c.code,
                                style: AppTypography.monoCode.copyWith(
                                  color: isApplied
                                      ? AppColors.success
                                      : AppColors.skyPrimary,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                c.title,
                                style: AppTypography.caption.copyWith(
                                  color: isApplied
                                      ? AppColors.success
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    });
  }
}

extension _CouponBindingX on Bindings {
  FlightBookingController letFind() => Get.find<FlightBookingController>();
}
