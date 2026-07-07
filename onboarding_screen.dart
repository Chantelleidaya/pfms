import 'package:intl/intl.dart';

/// Formats dates used across the app (input fields and transaction lists).
class DateFormatterUtil {
  DateFormatterUtil._();

  /// mm/dd/yyyy - matches the placeholder style in the mockups.
  static String toInputFormat(DateTime date) {
    return DateFormat('MM/dd/yyyy').format(date);
  }

  /// e.g. "1 Jun 2026" - used in transaction list subtitles.
  static String toDisplayFormat(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }

  /// e.g. "June 2026" - used as a month label header.
  static String toMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }
}
