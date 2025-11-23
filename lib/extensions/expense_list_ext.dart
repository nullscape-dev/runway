import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/utils/paycheck.dart';

extension ExpenseListExt on List<Expense> {
  double getAccrued(DateTime date) {
    return fold<double>(0, (sum, expense) => sum + expense.getAccrued(date));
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
      final due = expense.schedule.findAfterOrSame(today).yesterday();
      final paycheck = Paycheck.findAfter(due);

      double req = fold<double>(
        0,
        (sum, e) => e.getAccrued(paycheck.yesterday(), includeDue: false),
      );

      if (req < minreq) {
        minreq = req;
      }
    }

    return minreq;
  }

  /// Gets a snapshot of all expenses between start (inclusive) and end (exclusive).
  Snapshot snapshot(DateTime start, DateTime end) {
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

    return Snapshot(
      expenses: expenses,
      start: start,
      end: end,
      totalAccrued: totalAccrued,
      totalDue: totalDue,
      floor: floor,
      floorDate: floorDate,
    );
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
}
