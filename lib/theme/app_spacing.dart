import 'package:material_ui/material_ui.dart';

/// Centralized spacing scale aligned with the Figma 4px/8px grid.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double ml = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
  static const double xxxl = 48;
  static const double hero = 56;
  static const double mega = 64;

  // Semantic layout spacing
  static const double pageHorizontal = lg;
  static const double sectionGap = lg;
  static const double cardPadding = base;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageHorizontal,
  );
}
