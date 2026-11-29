import 'package:intl/intl.dart';

sealed class Formats {
  static String currency(double amount) {
    return NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(amount);
  }

  static String currencyInt(int amount) {
    return NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(amount);
  }

  static String date(DateTime date, {bool year = false}) {
    return DateFormat('MMM d${year ? ', yyyy' : ''}').format(date);
  }
}
