import 'package:runway/models/expense.dart';
import 'package:runway/utils/paycheck.dart';

sealed class ExpenseUtil {
  static double floor(List<Expense> expenses, DateTime start) {
    if (expenses.isEmpty) return 0;

    // Find dates.
    Set<DateTime> targets = {};
    for (Expense expense in expenses) {
      DateTime due = expense.schedule.findAfterOrSame(start);
      DateTime target = Paycheck.findAfterOrSame(due);
      targets.add(target);
    }

    // Calculate minimum
    double expenseFloor = double.infinity;
    DateTime floorTarget = targets.first;
    for (DateTime target in targets) {
      double total = expenses.fold<double>(
        0,
        (sum, expense) => sum + expense.getAccrued(target),
      );

      if (total < expenseFloor) {
        expenseFloor = total;
        floorTarget = target;
      }
    }

    return expenseFloor -
        expenses.fold<double>(
          0,
          (sum, expense) =>
              sum +
              expense.getDueBetween(
                floorTarget,
                Paycheck.findAfter(floorTarget),
              ),
        );
  }
}
