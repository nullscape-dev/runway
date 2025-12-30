import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/models/window.dart';

extension ExpenseListExt on List<Expense> {
  /// Gets a snapshot of all expenses between start (inclusive) and end (exclusive).
  Snapshot snapshot(
    Account account,
    DateTime start,
    DateTime end, {
    filterExpenses = false,
  }) {
    if (isEmpty) {
      return Snapshot.empty(account: account, start: start, end: end);
    }
    List<ExpenseSnapshot> expenses = _buildExpenseSnapshots(start, end);

    double totalAccrued = 0, totalDue = 0;
    double floor = _getAccruedEndOfPeriod(start, account.paySchedule);
    for (final es in expenses) {
      totalAccrued += es.accrued;
      totalDue += es.due;

      // Accrued End of Period
      final accruedEop = _getAccruedEndOfPeriod(
        es.nextDue,
        account.paySchedule,
      );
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
      account: account,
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
    return fold<double>(0, (sum, ex) => sum + ex.getAccrued(target));
  }

  List<ExpenseSnapshot> _buildExpenseSnapshots(DateTime start, DateTime end) {
    List<ExpenseSnapshot> expenses = [];

    // Build the expense snapshots.
    for (Expense expense in this) {
      var nextDue = expense.schedule.findAfterOrSame(start);
      while (nextDue.isBeforeOrSame(expense.lastCleared)) {
        nextDue = expense.schedule.findAfter(nextDue);
      }

      final accrued = expense.getAccrued(end.yesterday());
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
    Account account,
    Window window, {
    filterExpenses = false,
  }) {
    final dates = window.getDates(account.paySchedule);
    return snapshot(
      account,
      dates.start,
      dates.end,
      filterExpenses: filterExpenses,
    );
  }

  double getRequiredIncome(Snapshot s0, DateTime next) {
    Snapshot s1 = snapshot(s0.account, s0.end, next);
    return s1.requiredBalance -
        (s0.totalAccrued - s0.floor) -
        s0.account.buffer;
  }
}
