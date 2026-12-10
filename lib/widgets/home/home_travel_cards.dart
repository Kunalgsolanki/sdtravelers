import 'package:material_ui/material_ui.dart';

import '../../models/home_tab_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../widgets/smooth_asset_image.dart';
import '../travel_components.dart';

class HomeTrustStrip extends StatelessWidget {
  const HomeTrustStrip({super.key, required this.items});

  final List<HomeIconItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F5F3),
        borderRadius: AppRadius.mediumBorder,
      ),
      child: Row(
        children: items
            .map(
              (item) => Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 13, color: AppColors.deepTurquoise),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class WelcomeOfferCard extends StatelessWidget {
  const WelcomeOfferCard({super.key, required this.offer, required this.onTap});

  final HomeOfferData offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFE9CF),
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeBorder,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.kicker, style: AppTypography.caption),
                    const SizedBox(height: AppSpacing.xs),
                    Text(offer.title, style: AppTypography.cardHeading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(offer.description, style: AppTypography.caption),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    offer.discount,
                    style: AppTypography.heading1.copyWith(
                      color: AppColors.darkNavy,
                      fontSize: 32,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.deepOrange,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        offer.couponCode,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.darkNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeStayCard extends StatelessWidget {
  const HomeStayCard({super.key, required this.stay, required this.onTap});

  final HomeStayItem stay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.largeBorder,
      child: TravelSurfaceCard(
        padding: EdgeInsets.zero,
        showShadow: true,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 110,
                  width: double.infinity,
                  child: SmoothAssetImage(
                    assetPath: stay.imagePath,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.large),
                    ),
                    semanticLabel: stay.name,
                  ),
                ),
                Positioned(
                  right: AppSpacing.xs,
                  top: AppSpacing.xs,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.deepTurquoise,
                      borderRadius: AppRadius.smallBorder,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 2,
                      ),
                      child: Text(
                        stay.rating,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '★★★',
                    style: TextStyle(color: Colors.orange, fontSize: 10),
                  ),
                  Text(
                    stay.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.darkNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(stay.location, style: AppTypography.caption),
                  Text(
                    '${stay.price}  /night',
                    style: AppTypography.cardHeading,
                  ),
                  Text(
                    '✓ Free cancellation',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.success,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BusBookingCard extends StatelessWidget {
  const BusBookingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return TravelSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.directions_bus_rounded,
                color: AppColors.deepTurquoise,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Pramukhswami Darshan Travels',
                  style: AppTypography.cardHeading,
                ),
              ),
              Text(
                '4.6/5',
                style: AppTypography.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('A/C Sleeper (2+1)', style: AppTypography.caption),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Flexible(
                child: Text(
                  '21:30',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heading3.copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  '11h 00m',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  '08:30',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heading3.copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  '₹1,100',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardHeading.copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Water bottle  ·  Blankets  ·  Charging point',
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}
