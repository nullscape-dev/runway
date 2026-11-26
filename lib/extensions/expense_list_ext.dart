import 'package:runway/components/paycheck_picker.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/paycheck_snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/snapshot.dart';

extension ExpenseListExt on List<Expense> {
  /// Gets a snapshot of all expenses between start (inclusive) and end (exclusive).
  PaycheckSnapshot snapshot(
    Account account,
    DateTime start,
    DateTime end, {
    bool includeOverdue = false,
  }) {
    if (isEmpty) {
      return PaycheckSnapshot.empty(account: account, start: start, end: end);
    }
    final allExpenses = _buildExpenseSnapshots(start);

    double totalAccrued = 0, totalDue = 0, totalOverdue = 0;
    double floor = _getAccruedEndOfPeriod(start, account.paySchedule);
    for (final es in allExpenses) {
      final accrued = start.isDate(end)
          ? 0.0
          : es.expense.getAccrued(end.yesterday());
      final due = start.isDate(end)
          ? 0.0
          : es.expense.getDueBetween(start, end);

      totalAccrued += accrued;
      if (es.expense.isOverdue) {
        totalOverdue += due;
      } else {
        totalDue += due;
      }

      // Accrued End of Period
      final accruedEop = _getAccruedEndOfPeriod(
        es.nextDue,
        account.paySchedule,
      );
      if (accruedEop < floor) {
        floor = accruedEop;
      }
    }

    final expenses = allExpenses.where((es) {
      return es.nextDue.isBetween(start, end) &&
          (includeOverdue || !es.expense.isOverdue);
    }).toList();

    return PaycheckSnapshot(
      account: account,
      expenses: expenses,
      start: start,
      end: end,
      totalAccrued: totalAccrued,
      totalDue: totalDue,
      totalOverdue: includeOverdue ? totalOverdue : 0,
      floor: floor,
    );
  }

  OverviewSnapshot overview(Account account) {
    final today = DateTimeExt.today();
    return OverviewSnapshot(
      account: account,
      expenses: _buildExpenseSnapshots(today),
    );
  }

  double _getAccruedEndOfPeriod(DateTime date, RecurringDate paySchedule) {
    final target = paySchedule.findAfter(date).yesterday();
    return fold<double>(0, (sum, ex) => sum + ex.getAccrued(target));
  }

  List<ExpenseSnapshot> _buildExpenseSnapshots(DateTime start) {
    final expenses = <ExpenseSnapshot>[];

    // Build the expense snapshots.
    for (Expense expense in this) {
      expenses.add(
        ExpenseSnapshot(expense: expense, nextDue: expense.nextDue(start)),
      );
    }

    // Sort by due date.
    expenses.sort((a, b) {
      if (a.expense.isOverdue != b.expense.isOverdue) {
        return a.expense.isOverdue ? -1 : 1;
      } else {
        return a.nextDue.compareTo(b.nextDue);
      }
    });
    return expenses;
  }

  PaycheckSnapshot snapshotPaycheck(Account account, int index) {
    final start = PaycheckPicker.getPaycheckStart(account, index);
    final end = PaycheckPicker.getPaycheckEnd(account, index);
    return snapshot(account, start, end, includeOverdue: index == 0);
  }

  double getRequiredIncome(PaycheckSnapshot s0, DateTime next) {
    PaycheckSnapshot s1 = snapshot(s0.account, s0.end, next);
    return (s1.requiredBalance - s1.totalOverdue - s1.account.buffer) -
        (s0.totalAccrued - s0.floor);
  }
}
