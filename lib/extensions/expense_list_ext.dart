import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/paycheck_snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/snapshot.dart';

const _floorSamplePaycheckCount = 12;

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
    final reserve = _getReserve(account, start, end, allExpenses);
    final (totalDue, totalOverdue) = _getDue(start, end, allExpenses);

    final expenses = allExpenses.where((es) {
      return es.nextDue.isBetween(start, end) &&
          (includeOverdue || !es.expense.isOverdue);
    }).toList();

    return PaycheckSnapshot(
      account: account,
      expenses: expenses,
      start: start,
      end: end,
      reserve: reserve,
      totalDue: totalDue,
      totalOverdue: includeOverdue ? totalOverdue : 0,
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

  Set<DateTime> _getSampleDates(
    Account account,
    DateTime start,
    List<ExpenseSnapshot> expenses,
  ) {
    var date = account.paySchedule.findBeforeOrSame(start);
    var sampleDates = {date};
    for (var i = 0; i < _floorSamplePaycheckCount - 1; i++) {
      date = account.paySchedule.findAfter(date);
      sampleDates.add(date);
    }
    for (final expense in expenses) {
      if (expense.nextDue.isAfter(date)) {
        date = account.paySchedule.findBeforeOrSame(expense.nextDue);
        sampleDates.add(date);
      }
    }
    return sampleDates;
  }

  double _getReserve(
    Account account,
    DateTime start,
    DateTime end,
    List<ExpenseSnapshot> expenses,
  ) {
    var accrued = 0.0;
    var floor = double.infinity;
    for (final sampleDate in _getSampleDates(account, start, expenses)) {
      final accruedAtPaycheckEnd = _getAccruedEndOfPeriod(
        sampleDate,
        account.paySchedule,
      );
      if (accruedAtPaycheckEnd < floor) floor = accruedAtPaycheckEnd;
    }

    for (final expenseSnapshot in expenses) {
      if (!start.isDate(end)) {
        accrued += expenseSnapshot.expense.getAccrued(end.yesterday());
      }
    }

    return accrued - floor + account.buffer;
  }

  (double, double) _getDue(
    DateTime start,
    DateTime end,
    List<ExpenseSnapshot> expenses,
  ) {
    var totalDue = 0.0;
    var totalOverdue = 0.0;
    if (start.isDate(end)) return (totalDue, totalOverdue);

    for (final expenseSnapshot in expenses) {
      final due = expenseSnapshot.expense.getDueBetween(start, end);
      if (expenseSnapshot.expense.isOverdue) {
        totalOverdue += due;
      } else {
        totalDue += due;
      }
    }
    return (totalDue, totalOverdue);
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
    final start = account.getPaycheckStart(index);
    final end = account.getPaycheckEnd(index);
    return snapshot(account, start, end, includeOverdue: index == 0);
  }

  double getRequiredIncome(PaycheckSnapshot s0, DateTime next) {
    final s1 = snapshot(s0.account, s0.end, next);
    return s1.reserve + s1.due - s0.reserve;
  }
}
