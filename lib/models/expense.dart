import 'package:isar/isar.dart';
import 'package:runway/utils/date_util.dart';

part 'expense.g.dart';

@collection
class Expense {
  Id id = Isar.autoIncrement; // you can also use id = null to auto increment

  late String name;
  late double amount;
  late DateTime startDate;

  @enumerated
  late Frequency frequency;

  /// Gets the accrued amount that should be available on the target date.
  double getAccrued(DateTime target) {
    DateTime prev = DateUtil.findPreviousDate(target, startDate, frequency);
    DateTime next = DateUtil.getNextDateFromPrevious(prev, frequency);
    if (DateUtil.isSameDate(next, target)) {
      return amount;
    }

    int cycle = next.difference(prev).inDays;
    int elapsed = target.difference(prev).inDays;
    double t = elapsed / cycle;
    return amount * t;
  }

  /// Gets the accrued amount that should be available between start (inclusive) and end (exclusive) dates.
  double getAccruedBetween(DateTime start, DateTime end) {
    return getAccrued(end.add(Duration(days: -1))) + getDueBetween(start, end);
  }

  /// Gets the amount due between two dates.
  double getDueBetween(DateTime start, DateTime end) {
    double amount = 0;
    DateTime due = findDueDate(start);
    while (due.isBefore(end)) {
      amount += this.amount;
      due = findDueDate(due.add(Duration(days: 1)));
    }

    return amount;
  }

  DateTime findDueDate(DateTime from) {
    return DateUtil.findNextDate(from, startDate, frequency);
  }

  bool isDueToday() {
    DateTime today = DateUtil.today();
    return DateUtil.isSameDate(today, findDueDate(today));
  }
}
