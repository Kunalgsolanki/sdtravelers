import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import 'scroll_reveal.dart';

/// Interactive card container that lifts upward (-4px) with an expanded
/// shadow and sky-blue border accent on hover or press, matching the
/// `hover:-translate-y-1` motion language without hit-test oscillation.
class PressLiftCard extends StatefulWidget {
  const PressLiftCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.color,
    this.borderRadius,
    this.borderColor,
    this.hoverBorderColor,
    this.baseShadow,
    this.hoverShadow,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final Color? hoverBorderColor;
  final List<BoxShadow>? baseShadow;
  final List<BoxShadow>? hoverShadow;
  final Clip clipBehavior;

  @override
  State<PressLiftCard> createState() => _PressLiftCardState();
}

class _PressLiftCardState extends State<PressLiftCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  bool get _isActive => _isHovered || _isPressed;

  void _setPressed(bool value) {
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? AppRadius.largeBorder;
    final defaultBorder =
        widget.borderColor ?? AppColors.borderSubtle.withValues(alpha: 0.75);
    final activeBorder =
        widget.hoverBorderColor ?? AppColors.skyPrimary.withValues(alpha: 0.40);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.cardLift;

    final baseColor = widget.color ?? AppColors.surface;
    final activeColor = _isPressed
        ? Color.alphaBlend(
            AppColors.skyBright.withValues(alpha: 0.04),
            baseColor,
          )
        : baseColor;

    final defaultShadow = widget.baseShadow ?? AppShadows.soft;
    final activeShadow =
        widget.hoverShadow ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ];

    // Stationary hit-test target prevents hover-exit/re-enter flicker when the
    // inner card translates upward.
    return ScrollReveal(
      child: MouseRegion(
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (_) {
          if (!_isHovered) setState(() => _isHovered = true);
        },
        onExit: (_) {
          if (_isHovered) setState(() => _isHovered = false);
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.emphasized,
            transform: Matrix4.translationValues(
              0,
              _isPressed ? -1.0 : (_isHovered ? -4.0 : 0.0),
              0,
            ),
            clipBehavior: widget.clipBehavior,
            padding: widget.padding,
            decoration: BoxDecoration(
              color: activeColor,
              borderRadius: radius,
              border: Border.all(
                color: _isActive ? activeBorder : defaultBorder,
              ),
              boxShadow: _isActive ? activeShadow : defaultShadow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
