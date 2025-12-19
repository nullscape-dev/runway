import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/models/window.dart';

extension ExpenseListExt on List<Expense> {
  /// Gets a snapshot of all expenses between start (inclusive) and end (exclusive).
  Snapshot snapshot(
    DateTime start,
    DateTime end,
    RecurringDate paySchedule, {
    filterExpenses = false,
  }) {
    if (isEmpty) {
      return Snapshot.empty(start: start, end: end);
    }
    List<ExpenseSnapshot> expenses = _buildExpenseSnapshots(start, end);

    double totalAccrued = 0, totalDue = 0;
    double floor = _getAccruedEndOfPeriod(start, paySchedule);
    for (final es in expenses) {
      totalAccrued += es.accrued;
      totalDue += es.due;

      // Accrued End of Period
      final accruedEop = _getAccruedEndOfPeriod(es.nextDue, paySchedule);
      if (accruedEop < floor) {
        floor = accruedEop;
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
    );
    return snap;
  }

  double _getAccruedEndOfPeriod(DateTime date, RecurringDate paySchedule) {
    final target = paySchedule.findAfter(date).yesterday();
    return fold<double>(
      0,
      (sum, ex) => sum + ex.getAccrued(target, includeDue: false),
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

  Snapshot snapshotWindow(
    Window window,
    RecurringDate paycheck, {
    filterExpenses = false,
  }) {
    final dates = window.getDates(paycheck);
    return snapshot(
      dates.start,
      dates.end,
      paycheck,
      filterExpenses: filterExpenses,
    );
  }

  double getRequiredIncome(
    Snapshot s0,
    DateTime next,
    RecurringDate paySchedule,
  ) {
    Snapshot s1 = snapshot(s0.end, next, paySchedule);
    return s1.requiredBalance - (s0.totalAccrued - s0.floor);
  }
}
