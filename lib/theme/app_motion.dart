import 'package:flutter/animation.dart';

/// Centralized motion curves, durations, and spring physics matching the
/// SD Travelers web motion spec.
abstract final class AppMotion {
  static const Cubic emphasized = Cubic(0.22, 1.0, 0.36, 1.0);

  static const Duration header = Duration(milliseconds: 300);
  static const Duration shimmer = Duration(milliseconds: 900);
  static const Duration cardLift = Duration(milliseconds: 300);
  static const Duration imageZoom = Duration(milliseconds: 500);
  static const Duration fareDrawer = Duration(milliseconds: 240);
  static const Duration coachZoom = Duration(milliseconds: 620);
  static const Duration deckReveal = Duration(milliseconds: 450);
  static const Duration seatSelect = Duration(milliseconds: 200);
  static const Duration dropdown = Duration(milliseconds: 160);
  static const Duration tabSwitch = Duration(milliseconds: 250);
  static const Duration pulse = Duration(milliseconds: 1000);

  static const SpringDescription navSpring = SpringDescription(
    mass: 1,
    stiffness: 450,
    damping: 32,
  );
  static const SpringDescription tiltSpring = SpringDescription(
    mass: 1,
    stiffness: 200,
    damping: 22,
  );
  static const SpringDescription sheetSpring = SpringDescription(
    mass: 1,
    stiffness: 350,
    damping: 28,
  );
  static const SpringDescription confirmSpring = SpringDescription(
    mass: 1,
    stiffness: 320,
    damping: 24,
  );
}
