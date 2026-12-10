import 'package:material_ui/material_ui.dart';

import '../../configs/travel_search_config.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class TravelSearchHero extends StatelessWidget {
  const TravelSearchHero({super.key, required this.product});

  final TravelSearchProduct product;

  @override
  Widget build(BuildContext context) {
    if (product == TravelSearchProduct.hotels) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STAYS, MADE SIMPLE',
              style: AppTypography.label.copyWith(
                color: AppColors.deepTurquoise,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              product.heading,
              style: AppTypography.heading1.copyWith(color: AppColors.inkNavy),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              product.description,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.figmaNavBg,
        borderRadius: AppRadius.xlBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.deepTurquoise.withValues(alpha: 0.22),
              borderRadius: AppRadius.pillBorder,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(product.icon, size: 16, color: AppColors.skyPrimary),
                const SizedBox(width: 6),
                Text(
                  'SD Travelers ${product.label}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            product.heading,
            style: AppTypography.heading2.copyWith(
              color: AppColors.surface,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            product.description,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.surface.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}

class TravelSearchBenefits extends StatelessWidget {
  const TravelSearchBenefits({super.key, required this.product});

  final TravelSearchProduct product;

  @override
  Widget build(BuildContext context) {
    final benefits = switch (product) {
      TravelSearchProduct.hotels => const [
        (
          Icons.verified_user_outlined,
          'Verified stays',
          'Quality checked properties',
        ),
        (
          Icons.breakfast_dining_outlined,
          'Member benefits',
          'Special rates and flexible stays',
        ),
      ],
      TravelSearchProduct.buses => const [
        (Icons.gps_fixed_rounded, 'Live tracking', 'Know where your coach is'),
        (
          Icons.shield_outlined,
          'Safe travel',
          'Verified operators and support',
        ),
      ],
      TravelSearchProduct.trains => const [
        (
          Icons.train_outlined,
          'Travel choice',
          'Find a class that suits your journey',
        ),
        (
          Icons.support_agent_outlined,
          'Journey support',
          'Get help with your booking details',
        ),
      ],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why book with SD Travelers?',
          style: AppTypography.sectionHeading,
        ),
        const SizedBox(height: AppSpacing.sm),
        ...benefits.map(
          (benefit) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _TravelSearchBenefitTile(
              icon: benefit.$1,
              title: benefit.$2,
              subtitle: benefit.$3,
            ),
          ),
        ),
      ],
    );
  }
}

class _TravelSearchBenefitTile extends StatelessWidget {
  const _TravelSearchBenefitTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.largeBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.deepTurquoise),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
