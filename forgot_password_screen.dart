import 'package:intl/intl.dart';

/// Formats numeric amounts into the "KES 12,345" style used across mockups.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _formatter = NumberFormat.decimalPattern('en_US');

  static String format(double amount) {
    return 'KES ${_formatter.format(amount)}';
  }

  /// Formats without the currency prefix, e.g. "12,345".
  static String formatPlain(double amount) {
    return _formatter.format(amount);
  }
}
