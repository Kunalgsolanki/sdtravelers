import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../utils/constants.dart';

/// Displays the SD Travelers rounded brand emblem using the website logo.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 132, this.showShadow = true});

  const BrandMark.splash({super.key}) : size = 132, showShadow = true;

  const BrandMark.header({super.key}) : size = 36, showShadow = true;

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = size * (36 / 132);
    final inset = size * (10 / 132);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(inset),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.glassBorder, width: 1),
        boxShadow: showShadow
            ? (size >= 80 ? AppShadows.brandMark : AppShadows.soft)
            : null,
      ),
      child: Image.asset(
        AppConstants.brandMarkAsset,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        semanticLabel: AppConstants.appName,
      ),
    );
  }
}
