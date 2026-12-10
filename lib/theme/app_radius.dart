import 'package:material_ui/material_ui.dart';

/// Centralized corner radius tokens extracted from the SD Travelers Figma file.
abstract final class AppRadius {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double xl = 24;
  static const double brandMark = 36;
  static const double pill = 999;

  static final BorderRadius smallBorder = BorderRadius.circular(small);
  static final BorderRadius mediumBorder = BorderRadius.circular(medium);
  static final BorderRadius largeBorder = BorderRadius.circular(large);
  static final BorderRadius xlBorder = BorderRadius.circular(xl);
  static final BorderRadius brandMarkBorder = BorderRadius.circular(brandMark);
  static final BorderRadius pillBorder = BorderRadius.circular(pill);
}
