import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../utils/constants.dart';

/// Animated pill + dot indicator synchronized with onboarding pagination.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.onStepTap,
  });

  final int count;
  final int currentIndex;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${currentIndex + 1} of $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (index) {
          final isActive = index == currentIndex;
          final dot = AnimatedContainer(
            duration: AppConstants.microDuration,
            curve: Curves.easeOutCubic,
            width: isActive ? 28 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.deepTurquoise
                  : AppColors.indicatorInactive,
              borderRadius: AppRadius.pillBorder,
            ),
          );

          if (onStepTap == null) {
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: index == 0 || index == count - 1
                    ? AppSpacing.xs
                    : AppSpacing.xs,
              ),
              child: dot,
            );
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onStepTap!(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.sm,
              ),
              child: dot,
            ),
          );
        }),
      ),
    );
  }
}
