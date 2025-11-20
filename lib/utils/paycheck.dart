import 'package:runway/models/settings.dart';
import 'package:runway/utils/date_util.dart';

sealed class Paycheck {
  /// Finds the next paycheck after a date.
  static DateTime findAfter(DateTime date, {bool inclusive = false}) {
    if (AppSettings.payFrequency != Frequency.daily) {
      final paycheck = DateUtil.findNextDate(
        date,
        AppSettings.payStartDate,
        AppSettings.payFrequency,
      );
      return paycheck == date && !inclusive
          ? DateUtil.getNextDateFromPrevious(paycheck, AppSettings.payFrequency)
          : paycheck;
    } else {
      return date.add(Duration(days: inclusive ? 0 : 1));
    }
  }

  /// Gets the next paycheck.
  static DateTime get() => findAfter(DateUtil.today());
}
