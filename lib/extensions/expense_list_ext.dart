import 'package:runway/components/paycheck_picker.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/snapshot.dart';

extension ExpenseListExt on List<Expense> {
  /// Gets a snapshot of all expenses between start (inclusive) and end (exclusive).
  Snapshot snapshot(
    Account account,
    DateTime start,
    DateTime end, {
    bool includeOverdue = false,
  }) {
    if (isEmpty) {
      return Snapshot.empty(account: account, start: start, end: end);
    }
    List<ExpenseSnapshot> expenses = _buildExpenseSnapshots(start, end);

    double totalAccrued = 0, totalDue = 0, totalOverdue = 0;
    double floor = _getAccruedEndOfPeriod(start, account.paySchedule);
    for (final es in expenses) {
      totalAccrued += es.accrued;
      if (es.expense.isOverdue) {
        totalOverdue += es.due;
      } else {
        totalDue += es.due;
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

    expenses = expenses.where((es) {
      return es.nextDue.isBetween(start, end) &&
          (includeOverdue || !es.expense.isOverdue);
    }).toList();

    return Snapshot(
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

  Snapshot overview(Account account) {
    DateTime today = DateTimeExt.today();
    if (isEmpty) {
      return Snapshot.empty(account: account, start: today, end: today);
    }
    List<ExpenseSnapshot> expenses = _buildExpenseSnapshots(today, today);

    return Snapshot(
      account: account,
      expenses: expenses,
      start: today,
      end: today,
    );
  }

  double _getAccruedEndOfPeriod(DateTime date, RecurringDate paySchedule) {
    final target = paySchedule.findAfter(date).yesterday();
    return fold<double>(0, (sum, ex) => sum + ex.getAccrued(target));
  }

  List<ExpenseSnapshot> _buildExpenseSnapshots(DateTime start, DateTime end) {
    final expenses = <ExpenseSnapshot>[];

    // Build the expense snapshots.
    for (Expense expense in this) {
      DateTime nextDue;
      if (expense.isOverdue) {
        nextDue = start;
      } else {
        nextDue = expense.schedule!.findAfterOrSame(start);
        while (nextDue.isBeforeOrSame(expense.lastCleared)) {
          nextDue = expense.schedule!.findAfter(nextDue);
        }
      }

      double accrued = 0, due = 0;
      if (!start.isDate(end)) {
        accrued = expense.getAccrued(end.yesterday());
        due = expense.getDueBetween(start, end);
      }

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
    expenses.sort((a, b) {
      if (a.expense.isOverdue != b.expense.isOverdue) {
        return a.expense.isOverdue ? -1 : 1;
      } else {
        return a.nextDue.compareTo(b.nextDue);
      }
    });
    return expenses;
  }

  Snapshot snapshotPaycheck(Account account, int index) {
    final start = PaycheckPicker.getPaycheckStart(account, index);
    final end = PaycheckPicker.getPaycheckEnd(account, index);
    return snapshot(account, start, end, includeOverdue: index == 0);
  }

  double getRequiredIncome(Snapshot s0, DateTime next) {
    Snapshot s1 = snapshot(s0.account, s0.end, next);
    return (s1.requiredBalance - s1.totalOverdue - s1.account.buffer) -
        (s0.totalAccrued - s0.floor);
  }
}
