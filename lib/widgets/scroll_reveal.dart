import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Fades and lifts content into view when it reaches its nearest scroll viewport.
///
/// Lazy list items animate as they are built near the viewport. For eagerly
/// built scroll content, the position listener reveals each child the first
/// time it scrolls into view. Revealed children detach from the listener.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({super.key, required this.child});

  final Widget child;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal> {
  ScrollPosition? _position;
  bool _isVisible = false;
  bool _disableAnimations = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (_disableAnimations) {
      _isVisible = true;
      _detachPosition();
      return;
    }

    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _detachPosition();
      _position = position;
      _position?.addListener(_handleScroll);
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleScroll());
    }
    if (position == null && !_isVisible) _isVisible = true;
  }

  void _handleScroll() {
    if (!mounted || _isVisible) return;
    final position = _position;
    final childObject = context.findRenderObject();
    if (position == null ||
        !position.hasViewportDimension ||
        childObject is! RenderBox ||
        !childObject.hasSize) {
      _show();
      return;
    }

    final viewport = RenderAbstractViewport.maybeOf(childObject);
    if (viewport == null) {
      _show();
      return;
    }

    final reveal = viewport.getOffsetToReveal(childObject, 0).offset;
    final horizontal = position.axis == Axis.horizontal;
    final extent = horizontal
        ? childObject.size.width
        : childObject.size.height;
    final edge = position.viewportDimension * 0.15;
    final intersectsViewport =
        reveal + extent > position.pixels - edge &&
        reveal < position.pixels + position.viewportDimension + edge;
    if (intersectsViewport) _show();
  }

  void _show() {
    if (!mounted || _isVisible) return;
    _detachPosition();
    setState(() => _isVisible = true);
  }

  void _detachPosition() {
    _position?.removeListener(_handleScroll);
    _position = null;
  }

  @override
  void dispose() {
    _detachPosition();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = _disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 360);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: _isVisible ? 1 : 0),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 14),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
