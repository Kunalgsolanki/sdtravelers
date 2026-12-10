import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/empty_state_view.dart';
import '../../../widgets/press_lift_card.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../../../widgets/travel_components.dart';
import '../../home/controller/home_controller.dart';

/// Saved wishlists screen accessible from the sidebar drawer and top bar.
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  late final List<int> _savedIndices = [0, 1];
  late final HomeController _homeController;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<HomeController>()) {
      HomeBinding().dependencies();
    }
    _homeController = Get.find<HomeController>();
  }

  @override
  Widget build(BuildContext context) {
    final allStays = _homeController.stays;
    final savedStays = _savedIndices
        .where((i) => i >= 0 && i < allStays.length)
        .map((i) => (i, allStays[i]))
        .toList();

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
                kicker: 'SAVED · ${savedStays.length} ITEMS',
                title: 'My Wishlists',
                onBack: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: savedStays.isEmpty
                    ? ListView(
                        children: const [
                          EmptyStateView(
                            icon: Icons.favorite_border_rounded,
                            title: 'Your wishlist is empty',
                            subtitle: 'Tap the heart icon on stays, flights, or tours to save them here.',
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: savedStays.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, idx) {
                          final (stayIndex, stay) = savedStays[idx];
                          return PressLiftCard(
                            borderRadius: AppRadius.xlBorder,
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: AppRadius.largeBorder,
                                  child: SizedBox(
                                    width: 88,
                                    height: 88,
                                    child: SmoothAssetImage(
                                      assetPath: stay.imagePath,
                                      fit: BoxFit.cover,
                                      borderRadius: BorderRadius.zero,
                                      semanticLabel: stay.name,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        stay.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.cardHeading
                                            .copyWith(
                                              color: AppColors.inkNavy,
                                              fontSize: 15,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        stay.location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption,
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.star_rounded,
                                            size: 14,
                                            color: AppColors.primaryOrange,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            stay.rating,
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: AppColors.inkNavy,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Text(
                                            stay.price,
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: AppColors.skyPrimary,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove from wishlist',
                                  onPressed: () {
                                    setState(
                                      () => _savedIndices.remove(stayIndex),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Removed ${stay.name} from wishlist',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.favorite_rounded,
                                    color: AppColors.urgent,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
