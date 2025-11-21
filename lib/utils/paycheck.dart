import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/settings.dart';

sealed class Paycheck {
  static RecurringDate get schedule => AppSettings.paySchedule;

  static bool isDaily() => AppSettings.paySchedule.frequency == Period.daily;

  /// Finds the next paycheck after a date.
  static DateTime findAfter(DateTime date) {
    return AppSettings.paySchedule.findAfter(date);
  }

  /// Finds the next paycheck after or on a date.
  static DateTime findAfterOrSame(DateTime date) {
    return AppSettings.paySchedule.findAfterOrSame(date);
  }

  /// Gets the current paycheck.
  static DateTime current() {
    return AppSettings.paySchedule.findBeforeOrSame(DateTimeExt.today());
  }

  /// Gets the next paycheck.
  static DateTime next() => findAfter(DateTimeExt.today());
}
