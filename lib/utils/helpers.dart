import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Guards nullable strings from rendering raw "null" or blank gaps on screen.
extension NullableStringDisplayX on String? {
  String orPlaceholder([String fallback = '-']) {
    final trimmed = this?.trim();
    if (trimmed == null || trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
      return fallback;
    }
    return trimmed;
  }
}

/// Shared formatting and haptic feedback utilities.
abstract final class AppHelpers {
  static String formatNumber(num value, {String? locale}) {
    return NumberFormat.decimalPattern(locale).format(value);
  }

  static String formatCurrency(
    num amount, {
    String symbol = '₹',
    int decimalDigits = 0,
    String? locale,
  }) {
    return NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimalDigits,
    ).format(amount);
  }

  static String formatDate(DateTime date, {String? locale}) {
    return DateFormat('d MMM y', locale).format(date);
  }

  static Future<void> hapticSelection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // Haptics may be unsupported on desktop/web environments.
    }
  }

  static Future<void> hapticLight() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {
      // Haptics may be unsupported on desktop/web environments.
    }
  }
}
