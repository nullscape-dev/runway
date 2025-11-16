import 'package:intl/intl.dart';

sealed class Currency {
  static String format(double amount) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    return formatter.format(amount);
  }
}
