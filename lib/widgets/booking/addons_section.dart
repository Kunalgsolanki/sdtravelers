import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/flights/controller/flight_booking_controller.dart';
import '../../models/flight_booking_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Add-ons section: seats, meals, baggage, insurance, price lock.
class AddonsSection extends StatelessWidget {
  const AddonsSection({super.key});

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

    return Obx(
      () => Column(
        children: [
          _SectionCard(
            icon: Icons.airline_seat_recline_normal_rounded,
            title: 'Seat Preference',
            child: Column(
              children: SeatPreference.values.map((s) {
                return _OptionTile<SeatPreference>(
                  label: s.label,
                  price: s.pricePerPax > 0 ? s.pricePerPax : null,
                  priceLabel: s.pricePerPax > 0
                      ? '+ ₹${s.pricePerPax}/pax'
                      : 'Included',
                  selected: p.seatPreference.value == s,
                  onTap: () => p.selectSeatPreference(s),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _SectionCard(
            icon: Icons.restaurant_rounded,
            title: 'In-Flight Meal',
            child: Column(
              children: MealPreference.values.map((m) {
                return _OptionTile<MealPreference>(
                  label: m.label,
                  price: m.pricePerPax > 0 ? m.pricePerPax : null,
                  priceLabel: m.pricePerPax > 0
                      ? '+ ₹${m.pricePerPax}'
                      : 'No charge',
                  selected: p.mealPreference.value == m,
                  onTap: () => p.selectMealPreference(m),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _SectionCard(
            icon: Icons.luggage_rounded,
            title: 'Extra Baggage',
            child: Column(
              children: BaggagePreference.values.map((b) {
                return _OptionTile<BaggagePreference>(
                  label: b.label,
                  price: b.price > 0 ? b.price : null,
                  priceLabel: b.price > 0 ? '+ ₹${b.price}' : 'Included',
                  selected: p.baggagePreference.value == b,
                  onTap: () => p.selectBaggagePreference(b),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToggleTile(
            icon: Icons.health_and_safety_rounded,
            iconColor: AppColors.success,
            title: 'Trip Secure Insurance',
            subtitle: '₹349/pax · 24/7 medical + trip protection',
            value: p.insuranceEnabled.value,
            onChanged: p.setInsuranceEnabled,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ToggleTile(
            icon: Icons.lock_rounded,
            iconColor: AppColors.warning,
            title: 'Price Lock (₹199)',
            subtitle: 'Lock this fare for 24 hours before booking',
            value: p.priceLocked.value,
            onChanged: (_) => p.togglePriceLock(),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              8,
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: AppColors.skyPrimary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTypography.cardHeading.copyWith(
                    color: AppColors.inkNavy,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: AppColors.borderSubtle, height: 1),
          Padding(padding: const EdgeInsets.all(AppSpacing.sm), child: child),
        ],
      ),
    );
  }
}

class _OptionTile<T> extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.priceLabel,
    required this.selected,
    required this.onTap,
    this.price,
  });

  final String label;
  final String priceLabel;
  final bool selected;
  final VoidCallback onTap;
  final int? price;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.turquoiseTint : AppColors.surfaceSubtle,
          borderRadius: AppRadius.mediumBorder,
          border: Border.all(
            color: selected ? AppColors.skyPrimary : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.skyPrimary : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.skyPrimary : AppColors.textMuted,
                  width: 2,
                ),
              ),
              child: selected
                  ? Icon(Icons.check_rounded, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: AppColors.inkNavy,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Text(
              priceLabel,
              style: AppTypography.caption.copyWith(
                color: selected ? AppColors.skyPrimary : AppColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: AppRadius.mediumBorder,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.cardHeading.copyWith(
                    color: AppColors.inkNavy,
                    fontSize: 13.5,
                  ),
                ),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.skyPrimary,
          ),
        ],
      ),
    );
  }
}
