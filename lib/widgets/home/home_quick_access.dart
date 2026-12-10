import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../travel_components.dart';

class HomeQuickAccessItem {
  const HomeQuickAccessItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class HomeQuickAccess extends StatelessWidget {
  const HomeQuickAccess({super.key, required this.items});

  final List<HomeQuickAccessItem> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const TravelSectionHeader(title: 'Quick access'),
      const SizedBox(height: AppSpacing.sm),
      GridView.builder(
        itemCount: items.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: 64,
          crossAxisSpacing: AppSpacing.xs,
          mainAxisSpacing: AppSpacing.xs,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return Material(
            color: AppColors.surface,
            borderRadius: AppRadius.mediumBorder,
            child: InkWell(
              onTap: item.onTap,
              borderRadius: AppRadius.mediumBorder,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.mediumBorder,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, size: 19, color: AppColors.skyPrimary),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkNavy,
                        fontSize: 8.5,
                        height: 1.12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ],
  );
}
