import 'package:intl/intl.dart';

/// Shared date, number, and currency formatting helpers built on `intl`.
abstract final class FormatHelpers {
  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatInr(num amount) => _inrFormat.format(amount);

  static String formatSignedInr(num amount) =>
      amount < 0 ? '-${_inrFormat.format(amount.abs())}' : _inrFormat.format(amount);

  static String formatRs(num amount) =>
      'Rs ${NumberFormat.decimalPattern('en_IN').format(amount)}';

  static String formatShortDate(DateTime date) =>
      DateFormat('d MMM yyyy').format(date);

  static String formatDayMonth(DateTime date) =>
      DateFormat('EEE, d MMM').format(date);

  static String formatDdMmYyyy(DateTime date) =>
      DateFormat('dd/MM/yyyy').format(date);
}
