import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/constants.dart';

enum AppButtonVariant { primaryOrange, turquoise, glass, ghost }

/// Centralized primary and secondary button component for SD Travelers.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.turquoise,
    this.trailingIcon,
    this.leadingIcon,
    this.isLoading = false,
    this.isExpanded = true,
    this.height = AppConstants.ctaHeight,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final bool isLoading;
  final bool isExpanded;
  final double height;
  final String? semanticLabel;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  Color get _foregroundColor {
    switch (widget.variant) {
      case AppButtonVariant.primaryOrange:
      case AppButtonVariant.glass:
        return AppColors.darkNavy;
      case AppButtonVariant.turquoise:
        return AppColors.surface;
      case AppButtonVariant.ghost:
        return AppColors.textMuted;
    }
  }

  BoxDecoration _decoration() {
    switch (widget.variant) {
      case AppButtonVariant.primaryOrange:
        return BoxDecoration(
          color: _isEnabled
              ? AppColors.deepOrange
              : AppColors.deepOrange.withValues(alpha: 0.55),
          borderRadius: AppRadius.largeBorder,
          boxShadow: [
            BoxShadow(
              color: AppColors.deepOrange.withValues(alpha: 0.24),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        );
      case AppButtonVariant.turquoise:
        return BoxDecoration(
          color: _isEnabled
              ? AppColors.skyPrimary
              : AppColors.skyPrimary.withValues(alpha: 0.45),
          borderRadius: AppRadius.largeBorder,
        );
      case AppButtonVariant.glass:
        return BoxDecoration(
          gradient: AppGradients.glassSurface,
          borderRadius: AppRadius.largeBorder,
          border: Border.all(color: AppColors.borderSubtle),
          boxShadow: AppShadows.soft,
        );
      case AppButtonVariant.ghost:
        return BoxDecoration(borderRadius: AppRadius.mediumBorder);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = _foregroundColor;

    final content = Row(
      mainAxisSize: widget.isExpanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        else ...[
          if (widget.leadingIcon != null) ...[
            Icon(widget.leadingIcon, size: 18, color: fg),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.button.copyWith(color: fg),
            ),
          ),
          if (widget.trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(widget.trailingIcon, size: 18, color: fg),
          ],
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.semanticLabel ?? widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: _isEnabled
            ? () => setState(() => _isPressed = false)
            : null,
        onTap: _isEnabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: AppConstants.microDuration,
            height: widget.height,
            constraints: const BoxConstraints(
              minHeight: AppConstants.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ml),
            decoration: _decoration(),
            alignment: Alignment.center,
            child: content,
          ),
        ),
      ),
    );
  }
}
