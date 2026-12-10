import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Displays bundled destination photography cleanly with rounded clipping.
class SmoothAssetImage extends StatelessWidget {
  const SmoothAssetImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
  });

  final String assetPath;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? AppRadius.xlBorder,
      child: Image.asset(
        assetPath,
        fit: fit,
        gaplessPlayback: true,
        filterQuality: FilterQuality.high,
        semanticLabel: semanticLabel,
        errorBuilder: (context, error, stackTrace) {
          return ColoredBox(
            color: AppColors.surfaceSubtle,
            child: Center(
              child: Icon(
                Icons.image_outlined,
                color: AppColors.textMuted,
                size: 32,
              ),
            ),
          );
        },
      ),
    );
  }
}
