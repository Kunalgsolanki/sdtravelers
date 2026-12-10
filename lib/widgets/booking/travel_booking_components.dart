import 'package:material_ui/material_ui.dart';

import '../../models/travel_product_search.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class TravelBookingProgress extends StatelessWidget {
  const TravelBookingProgress({super.key, required this.currentStep});

  final int currentStep;

  static const _steps = ['Details', 'Guests', 'Review', 'Payment', 'Done'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: _steps.indexed.map((entry) {
          final (index, label) = entry;
          final complete = index < currentStep;
          final current = index == currentStep;
          final color = complete || current
              ? AppColors.deepTurquoise
              : AppColors.borderSubtle;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: complete
                            ? Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              )
                            : Text(
                                '${index + 1}',
                                style: AppTypography.caption.copyWith(
                                  color: current
                                      ? Colors.white
                                      : AppColors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: current
                              ? AppColors.deepTurquoise
                              : AppColors.textMuted,
                          fontSize: 9,
                          fontWeight: current
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < _steps.length - 1)
                  Container(
                    height: 2,
                    width: 12,
                    margin: const EdgeInsets.only(bottom: 16),
                    color: index < currentStep
                        ? AppColors.deepTurquoise
                        : AppColors.borderSubtle,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class TravelBookingCard extends StatelessWidget {
  const TravelBookingCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
  });

  final String title;
  final Widget child;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.deepTurquoise),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(child: Text(title, style: AppTypography.cardHeading)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class TravelBookingListingCard extends StatelessWidget {
  const TravelBookingListingCard({
    super.key,
    required this.listing,
    required this.onTap,
  });

  final TravelSearchListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.xlBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.xlBorder,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.xlBorder,
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: AppRadius.mediumBorder,
                child: Image.asset(
                  listing.imageAsset,
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 76,
                    height: 76,
                    color: AppColors.figmaSkyTint,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.directions_transit_rounded,
                      color: AppColors.deepTurquoise,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(listing.title, style: AppTypography.cardHeading),
                    const SizedBox(height: 3),
                    Text(
                      listing.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Rs ${listing.price}',
                      style: AppTypography.price.copyWith(
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
