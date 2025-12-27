import 'package:isar_community/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/recurring_date.dart';

part 'expense.g.dart';

@collection
class Expense {
  Id id = Isar.autoIncrement; // you can also use id = null to auto increment

  late String name;
  late double amount;
  late RecurringDate schedule;
  final account = IsarLink<Account>();

  @ignore
  bool get isSaved => id != Isar.autoIncrement;

  double getAccrued(DateTime date, {bool includeDue = false}) {
    final prev = schedule.findBeforeOrSame(date);
    final next = schedule.findAfter(date);

    if (prev.isDate(date) && includeDue) {
      return amount;
    } else {
      int cycle = next.difference(prev).inDays;
      int elapsed = date.difference(prev).inDays;
      double t = elapsed / cycle;
      return amount * t;
    }
  }

  /// Gets the accrued amount that should be available between start (inclusive) and end (exclusive) dates.
  double getAccruedBetween(DateTime start, DateTime end) {
    if (start.isDate(end)) {
      return getAccrued(start);
    }
    final accrued = getAccrued(end.yesterday(), includeDue: false);
    final due = getDueBetween(start, end);
    return accrued + due;
  }

  /// Gets the amount due between two dates.
  double getDueBetween(DateTime start, DateTime end) {
    double amount = 0;
    DateTime due = schedule.findAfterOrSame(start);
    while (due.isBefore(end)) {
      amount += this.amount;
      due = schedule.findAfter(due);
    }

    return amount;
  }

  bool isDueToday() {
    DateTime today = DateTimeExt.today();
    return today.isDate(schedule.findAfterOrSame(today));
  }
}
