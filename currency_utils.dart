import 'package:intl/intl.dart';

class CurrencyUtils {
  static final NumberFormat _fmt = NumberFormat('#,##0.00', 'en_US');

  static String format(double amount) => 'Rs. ${_fmt.format(amount)}';

  static String formatShort(double amount) {
    if (amount >= 1000000) return 'Rs. ${(amount / 1000000).toStringAsFixed(2)}M';
    if (amount >= 1000)    return 'Rs. ${(amount / 1000).toStringAsFixed(1)}K';
    return 'Rs. ${amount.toStringAsFixed(2)}';
  }
}
