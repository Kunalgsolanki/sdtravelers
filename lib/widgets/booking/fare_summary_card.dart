import 'package:material_ui/material_ui.dart';

import '../../models/flight_booking_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_gradients.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Sticky fare summary card shown at the bottom of booking steps.
class FareSummaryCard extends StatelessWidget {
  const FareSummaryCard({
    super.key,
    required this.breakdown,
    required this.ctaLabel,
    required this.onCta,
    this.ctaEnabled = true,
    this.showDetails = true,
  });

  final FareBreakdown breakdown;
  final String ctaLabel;
  final VoidCallback onCta;
  final bool ctaEnabled;
  final bool showDetails;

  static String _fmt(int v) =>
      '₹${v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDetails)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: Column(
                  children: [
                    _FareRow(label: 'Base Fare', value: breakdown.baseFare),
                    _FareRow(
                      label: 'Taxes & Surcharges',
                      value: breakdown.taxes,
                    ),
                    if (breakdown.seats > 0)
                      _FareRow(label: 'Seats', value: breakdown.seats),
                    if (breakdown.meals > 0)
                      _FareRow(label: 'Meals', value: breakdown.meals),
                    if (breakdown.baggage > 0)
                      _FareRow(label: 'Baggage', value: breakdown.baggage),
                    if (breakdown.insurance > 0)
                      _FareRow(
                        label: 'Trip Secure Insurance',
                        value: breakdown.insurance,
                      ),
                    if (breakdown.discount > 0)
                      _FareRow(
                        label: 'Coupon Discount',
                        value: -breakdown.discount,
                        isDiscount: true,
                      ),
                    Divider(color: AppColors.borderSubtle, height: 20),
                    Row(
                      children: [
                        Text(
                          'Total Amount',
                          style: AppTypography.cardHeading.copyWith(
                            color: AppColors.inkNavy,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _fmt(breakdown.total),
                          style: AppTypography.price.copyWith(
                            color: AppColors.inkNavy,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: GestureDetector(
                onTap: ctaEnabled ? onCta : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: ctaEnabled ? AppGradients.skyAction : null,
                    color: ctaEnabled ? null : AppColors.borderSubtle,
                    borderRadius: AppRadius.largeBorder,
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ctaLabel,
                        style: AppTypography.button.copyWith(
                          color: ctaEnabled
                              ? AppColors.surface
                              : AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: ctaEnabled
                            ? AppColors.surface
                            : AppColors.textMuted,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  const _FareRow({
    required this.label,
    required this.value,
    this.isDiscount = false,
  });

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
