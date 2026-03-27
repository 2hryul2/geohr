import 'package:intl/intl.dart';

/// Centralized date/time formatting utilities.
/// Replaces multiple duplicate implementations from the original codebase.
class DateFormatter {
  DateFormatter._();

  static final _ddMmYyyy = DateFormat('dd-MM-yyyy');
  static final _hhMmSs = DateFormat('HH:mm:ss');
  static final _hhMm = DateFormat('HH:mm');
  static final _displayDate = DateFormat('yyyy-MM-dd');
  static final _displayDateTime = DateFormat('yyyy-MM-dd HH:mm');

  /// Format as DD-MM-YYYY (legacy DB compatible).
  static String formatDDMMYYYY(DateTime dt) => _ddMmYyyy.format(dt);

  /// Format as HH:mm:ss (24-hour, legacy DB compatible).
  static String formatHHMMSS(DateTime dt) => _hhMmSs.format(dt);

  /// Format as HH:mm for display.
  static String formatHHMM(DateTime dt) => _hhMm.format(dt);

  /// Format as YYYY-MM-DD (Firestore document ID).
  static String formatYYYYMMDD(DateTime dt) => _displayDate.format(dt);

  /// Format for display.
  static String formatDisplay(DateTime dt) => _displayDateTime.format(dt);

  /// Parse DD-MM-YYYY string (handles both zero-padded and non-padded).
  static DateTime parseDDMMYYYY(String str) {
    final parts = str.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date format: $str');
    }
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);
    return DateTime(year, month, day);
  }

  /// Parse HH:mm:ss string (handles both zero-padded and non-padded).
  static Duration parseHHMMSS(String str) {
    final parts = str.split(':');
    if (parts.length != 3) {
      throw FormatException('Invalid time format: $str');
    }
    return Duration(
      hours: int.parse(parts[0]),
      minutes: int.parse(parts[1]),
      seconds: int.parse(parts[2]),
    );
  }

  /// Get the YYYY-MM string for closing period IDs.
  static String formatYYYYMM(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
}
