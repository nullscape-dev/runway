import 'package:runway/models/expense.dart';
import 'package:runway/utils/paycheck.dart';

extension ExpenseListExt on List<Expense> {
  double getAccrued(DateTime date) {
    return fold<double>(0, (sum, expense) => sum + expense.getAccrued(date));
  }

  double getAccruedBetween(DateTime start, DateTime end) {
    return fold<double>(
      0,
      (sum, expense) => sum + expense.getAccruedBetween(start, end),
    );
  }

  double getDueBetween(DateTime start, DateTime end) {
    return fold<double>(
      0,
      (sum, expense) => sum + expense.getDueBetween(start, end),
    );
  }

  double calculateFloor(DateTime today) {
    if (isEmpty) return 0;

    double minreq = double.infinity;
    for (final expense in this) {
      final due = expense.schedule.findAfterOrSame(today);
      final paycheck = Paycheck.findAfter(due);
      final req =
          getAccruedBetween(due, paycheck) - getDueBetween(due, paycheck);

      if (req < minreq) {
        minreq = req;
      }
    }

    return minreq;
  }
}
