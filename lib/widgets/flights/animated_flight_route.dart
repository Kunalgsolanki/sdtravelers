import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// Animated horizontal flight route: a dashed line that "draws itself" and
/// a small airplane icon that slides from the departure dot to the arrival dot.
///
/// Trigger [controller] from outside (or let [AnimatedFlightOfferCard] own it).
class AnimatedFlightRoute extends StatelessWidget {
  const AnimatedFlightRoute({
    super.key,
    required this.controller,
    required this.dateLabel,
  });

  final AnimationController controller;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    // Line progress: 0 → 1 over first 70 % of the controller range.
    final lineProgress = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.0, 0.70, curve: Curves.easeOut),
    );

    // Airplane position: starts at left-end, reaches right-end by 90 % of range.
    final planePosition = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.10, 0.90, curve: Curves.easeInOut),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Route row ────────────────────────────────────────────────────────
        SizedBox(
          height: 24,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final totalWidth = constraints.maxWidth;
              const dotR = 3.5;
              const planeW = 18.0;
              const lineH = 1.5;

              return AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final progress = lineProgress.value;
                  final planeFraction = planePosition.value;

                  // Airplane x center: travel between left-dot and right-dot.
                  final planeCenterX =
                      dotR +
                      (totalWidth - 2 * dotR - planeW) * planeFraction +
                      planeW / 2;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Left dashed segment (departure → plane)
                      Positioned(
                        left: dotR,
                        top: 0,
                        bottom: 0,
                        width: math.max(0, planeCenterX - planeW / 2 - dotR),
                        child: Opacity(
                          opacity: progress,
                          child: CustomPaint(
                            painter: _DashedLinePainter(
                              color: AppColors.skyBright.withValues(alpha: 0.6),
                              height: lineH,
                            ),
                          ),
                        ),
                      ),
                      // Right dashed segment (plane → arrival)
                      Positioned(
                        left: planeCenterX + planeW / 2,
                        top: 0,
                        bottom: 0,
                        right: dotR,
                        child: Opacity(
                          opacity: progress,
                          child: CustomPaint(
                            painter: _DashedLinePainter(
                              color: AppColors.borderSubtle.withValues(
                                alpha: 0.8,
                              ),
                              height: lineH,
                            ),
                          ),
                        ),
                      ),
                      // Departure dot
                      Positioned(
                        left: 0,
                        child: Container(
                          width: dotR * 2,
                          height: dotR * 2,
                          decoration: BoxDecoration(
                            color: AppColors.skyPrimary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      // Arrival dot
                      Positioned(
                        right: 0,
                        child: Container(
                          width: dotR * 2,
                          height: dotR * 2,
                          decoration: BoxDecoration(
                            color: AppColors.skyPrimary.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      // ✈ Airplane icon – slides + tiny vertical bob
                      Positioned(
                        left: planeCenterX - planeW / 2,
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            // subtle sine-wave altitude bob (feels alive)
                            -2.5 *
                                math.sin(planeFraction * math.pi).clamp(0, 1),
                          ),
                          child: Icon(
                            Icons.flight_rounded,
                            size: planeW,
                            color: AppColors.skyPrimary,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        // ── Date label below the route ────────────────────────────────────
        FadeTransition(
          opacity: CurvedAnimation(
            parent: controller,
            curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
          ),
          child: Text(
            dateLabel,
            style: AppTypography.caption.copyWith(
              color: AppColors.textMuted,
              fontSize: 10.5,
            ),
          ),
        ),
      ],
    );
  }
}

/// Paints a dashed horizontal line centred vertically.
class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color, this.height = 1.5});

  final Color color;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = height
      ..strokeCap = StrokeCap.round;

    const dashW = 4.0;
    const gapW = 3.0;
    final y = size.height / 2;
    var x = 0.0;

    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dashW, size.width), y),
        paint,
      );
      x += dashW + gapW;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) =>
      old.color != color || old.height != height;
}
