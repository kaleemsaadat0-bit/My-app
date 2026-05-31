import 'package:intl/intl.dart';

class AppDateUtils {
  static String today() => DateTime.now().toIso8601String().split('T')[0];

  static String todayFormatted() =>
      DateFormat('dd MMM yyyy').format(DateTime.now());

  static String format(String date) {
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }

  static String formatDateTime(int ts) {
    try {
      return DateFormat('dd MMM yyyy — hh:mm a')
          .format(DateTime.fromMillisecondsSinceEpoch(ts));
    } catch (_) {
      return '';
    }
  }
}
