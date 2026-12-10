import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';

/// Reusable entrance wrapper that applies staggered:
///   • SlideTransition  – subtle 14px-equivalent rise from below
///   • FadeTransition   – opacity 0 → 1
///   • ScaleTransition  – subtle 0.96 → 1.0 scale
///
/// Respects [MediaQuery.disableAnimationsOf] for reduced-motion accessibility.
class FlightCardEntrance extends StatefulWidget {
  const FlightCardEntrance({
    super.key,
    required this.child,
    required this.index,
    this.staggerDelay = const Duration(milliseconds: 45),
    this.maxStaggerDelay = const Duration(milliseconds: 270),
    this.duration = const Duration(milliseconds: 280),
  });

  final Widget child;
  final int index;
  final Duration staggerDelay;
  final Duration maxStaggerDelay;
  final Duration duration;

  @override
  State<FlightCardEntrance> createState() => _FlightCardEntranceState();
}

class _FlightCardEntranceState extends State<FlightCardEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _controller, curve: AppMotion.emphasized),
        );

    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
      ),
    );

    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.emphasized),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      return;
    }

    final delayMs = math.min(
      widget.staggerDelay.inMilliseconds * widget.index,
      widget.maxStaggerDelay.inMilliseconds,
    );
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}
