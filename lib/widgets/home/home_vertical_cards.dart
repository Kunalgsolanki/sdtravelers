import 'package:material_ui/material_ui.dart';

import '../../models/home_tab_item.dart';
import '../../models/website_vertical_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../press_lift_card.dart';
import '../travel_components.dart';

class HomePhotoCarousel extends StatelessWidget {
  const HomePhotoCarousel({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.items,
    required this.onItemTap,
    this.onSelectedItem,
    this.cardHeight = 168,
    this.cardWidth = 210,
  });

  final String title;
  final String actionLabel;
  final List<HomePhotoItem> items;
  final VoidCallback onItemTap;
  final ValueChanged<HomePhotoItem>? onSelectedItem;
  final double cardHeight;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TravelSectionHeader(
          title: title,
          actionLabel: actionLabel,
          onAction: onItemTap,
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final item = items[index];
              final subtitle = [
                if (item.subtitle?.isNotEmpty ?? false) item.subtitle!,
                if (item.price?.isNotEmpty ?? false) item.price!,
              ].join(' · ');
              return TravelPhotoTile(
                imagePath: item.imagePath,
                title: item.title,
                subtitle: subtitle.isEmpty ? null : subtitle,
                height: cardHeight,
                width: cardWidth,
                badge: item.badge ?? item.tag,
                badgeIcon: item.badgeIcon,
                onTap: () {
                  final onSelected = onSelectedItem;
                  if (onSelected == null) {
                    onItemTap();
                  } else {
                    onSelected(item);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class HomeBusRouteCard extends StatelessWidget {
  const HomeBusRouteCard({super.key, required this.route, required this.onTap});

  final WebsiteBusRoute route;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressLiftCard(
      onTap: onTap,
      borderRadius: AppRadius.largeBorder,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.directions_bus_rounded,
                size: 17,
                color: AppColors.deepTurquoise,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  route.operatorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.star_rounded,
                size: 14,
                color: AppColors.primaryOrange,
              ),
              Text(route.rating, style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${route.fromCity} → ${route.toCity}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.cardHeading.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${route.departureTime} – ${route.arrivalTime} · ${route.duration}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption,
          ),
          const Spacer(),
          Row(
            children: [
              if (route.hasLadiesSeat)
                Icon(
                  Icons.female_rounded,
                  size: 15,
                  color: AppColors.deepTurquoise,
                ),
              if (route.hasLiveGps) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Icons.gps_fixed_rounded,
                  size: 15,
                  color: AppColors.deepTurquoise,
                ),
              ],
              const Spacer(),
              Text(
                'From ₹${route.price}',
                style: AppTypography.cardHeading.copyWith(
                  color: AppColors.deepTurquoise,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
