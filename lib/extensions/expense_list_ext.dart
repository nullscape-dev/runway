import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/models/window.dart';
import 'package:runway/utils/paycheck.dart';

extension ExpenseListExt on List<Expense> {
  /// Gets a snapshot of all expenses between start (inclusive) and end (exclusive).
  Snapshot snapshot(DateTime start, DateTime end, {filterExpenses = false}) {
    if (isEmpty) {
      return Snapshot.empty(start: start, end: end);
    }
    List<ExpenseSnapshot> expenses = _buildExpenseSnapshots(start, end);

    double totalAccrued = 0, totalDue = 0;
    double floor = double.infinity;
    DateTime floorDate = start;
    for (final es in expenses) {
      totalAccrued += es.accrued;
      totalDue += es.due;

      final target = Paycheck.schedule.findAfter(es.nextDue).yesterday();
      final accruedEop = fold<double>(
        0,
        (sum, ex) => sum + ex.getAccrued(target, includeDue: false),
      );

      if (accruedEop < floor) {
        floor = accruedEop;
        floorDate = target;
      }
    }

    if (filterExpenses) {
      expenses = expenses
          .where((es) => es.nextDue.isBetween(start, end))
          .toList();
    }

    Snapshot snap = Snapshot(
      expenses: expenses,
      start: start,
      end: end,
      totalAccrued: totalAccrued,
      totalDue: totalDue,
      floor: floor,
      floorDate: floorDate,
    );
    return snap;
  }

  List<ExpenseSnapshot> _buildExpenseSnapshots(DateTime start, DateTime end) {
    List<ExpenseSnapshot> expenses = [];

    // Build the expense snapshots.
    for (Expense expense in this) {
      final nextDue = expense.schedule.findAfterOrSame(start);
      final accrued = expense.getAccrued(end.yesterday(), includeDue: false);
      final due = expense.getDueBetween(start, end);

      expenses.add(
        ExpenseSnapshot(
          expense: expense,
          periodStart: start,
          periodEnd: end,
          nextDue: nextDue,
          accrued: accrued,
          due: due,
        ),
      );
    }

    // Sort by due date.
    expenses.sort((a, b) => a.nextDue.compareTo(b.nextDue));
    return expenses;
  }

  Snapshot snapshotWindow(Window window, {filterExpenses = false}) {
    final dates = window.getDates();
    return snapshot(dates.start, dates.end, filterExpenses: filterExpenses);
  }

  double getRequiredIncome(Snapshot s0, DateTime next) {
    Snapshot s1 = snapshot(s0.end, next);
    return s1.requiredBalance - (s0.totalAccrued - s0.floor);
  }
}
