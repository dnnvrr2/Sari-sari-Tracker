import 'package:intl/intl.dart';

/// Locale-safe date and time formatting helpers that work reliably for both
/// English (`en`) and Bisaya/Cebuano (`ceb`) without throwing `LocaleDataException`.
class AppDateFormat {
  const AppDateFormat._();

  static String date(DateTime dt) {
    final local = dt.toLocal();
    return DateFormat('MMM d, y', 'en_US').format(local);
  }

  static String time(DateTime dt) {
    final local = dt.toLocal();
    return DateFormat('h:mm a', 'en_US').format(local);
  }

  static String dateTime(DateTime dt) {
    final local = dt.toLocal();
    return '${DateFormat('MMM d, y', 'en_US').format(local)} · ${DateFormat('h:mm a', 'en_US').format(local)}';
  }

  static String csvTimestamp(DateTime dt) {
    final local = dt.toLocal();
    return DateFormat('yyyy-MM-dd HH:mm:ss', 'en_US').format(local);
  }

  static String fileTimestamp(DateTime dt) {
    final local = dt.toLocal();
    return DateFormat('yyyyMMdd_HHmm', 'en_US').format(local);
  }
}
