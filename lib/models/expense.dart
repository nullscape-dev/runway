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
  double getAccruedAmount(DateTime target) {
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

  DateTime findDueDate(DateTime from) {
    return DateUtil.findNextDate(from, startDate, frequency);
  }

  bool isDueToday() {
    DateTime today = DateUtil.today();
    return DateUtil.isSameDate(today, findDueDate(today));
  }
}
