import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/constants.dart';
import '../smooth_asset_image.dart';
import '../travel_components.dart';

class FlightQuickActions extends StatelessWidget {
  const FlightQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    const actions = [
      (
        icon: Icons.flight_rounded,
        title: 'Flight status',
        subtitle: 'Live updates',
      ),
      (
        icon: Icons.shopping_bag_outlined,
        title: 'Duty free',
        subtitle: 'Shop before you fly',
      ),
      (
        icon: Icons.verified_user_outlined,
        title: 'Fast track',
        subtitle: 'Immigration',
      ),
    ];

    return Row(
      children: actions
          .map(
            (action) => Expanded(
              child: Container(
                height: 104,
                margin: const EdgeInsets.only(right: AppSpacing.xs),
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.largeBorder,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(action.icon, color: AppColors.deepTurquoise),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      action.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.darkNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      action.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(fontSize: 8),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class DestinationInspirationCard extends StatelessWidget {
  const DestinationInspirationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 184,
      child: ClipRRect(
        borderRadius: AppRadius.largeBorder,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const SmoothAssetImage(
              assetPath: AppConstants.welcomeHeroAsset,
              borderRadius: BorderRadius.zero,
              semanticLabel: 'Sunny tropical travel destination',
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.all(AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.94),
                  borderRadius: AppRadius.largeBorder,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR NEXT GREAT ESCAPE',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.deepTurquoise,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'A little farther. A little freer.',
                      style: AppTypography.cardHeading,
                    ),
                    Text(
                      'Explore beautiful Bali  →',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlightOfferPromos extends StatelessWidget {
  const FlightOfferPromos({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 172,
      child: Row(
        children: [
          Expanded(
            child: TravelPhotoTile(
              imagePath: AppConstants.onboardingHero2,
              title: 'Book together. Go further.',
              subtitle: 'Group flight benefits',
              badge: 'FLIGHT OFFERS',
              height: 172,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TravelPhotoTile(
              imagePath: AppConstants.onboardingHero1,
              title: 'Your next escape, for a little less.',
              subtitle: 'Explore flight offers',
              badge: 'FLIGHT OFFERS',
              height: 172,
            ),
          ),
        ],
      ),
    );
  }
}

class IndiaDiscoveryCard extends StatelessWidget {
  const IndiaDiscoveryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.turquoiseTint,
        borderRadius: AppRadius.largeBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INCREDIBLE INDIA',
            style: AppTypography.caption.copyWith(
              color: AppColors.deepTurquoise,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Big adventures.\nCloser to home.',
            style: AppTypography.heading2,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Find a new favourite, one flight away.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('More India flight deals coming soon.'),
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.deepOrange,
              foregroundColor: AppColors.darkNavy,
            ),
            child: const Text('Explore India  →'),
          ),
        ],
      ),
    );
  }
}
