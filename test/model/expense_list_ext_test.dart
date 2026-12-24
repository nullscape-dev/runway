import 'package:flutter_test/flutter_test.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/paycheck_snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/snapshot.dart';

RecurringDate _schedule(DateTime origin, Period period) => RecurringDate()
  ..origin = origin
  ..period = period;

Account _account({double income = 1000, double buffer = 100}) => Account()
  ..id = 1
  ..name = 'Checking'
  ..paySchedule = _schedule(DateTime(2024, 1, 5), Period.weekly)
  ..income = income
  ..buffer = buffer;

Account _accountWithPaySchedule({
  required DateTime origin,
  required Period period,
  double buffer = 100,
}) => Account()
  ..id = 1
  ..name = 'Checking'
  ..paySchedule = _schedule(origin, period)
  ..income = 1000
  ..buffer = buffer;

Expense _expense({
  required String name,
  required double amount,
  required DateTime origin,
  required Period period,
  int? lastClearedIndex = 0,
}) => Expense()
  ..name = name
  ..amount = amount
  ..schedule = _schedule(origin, period)
  ..lastClearedIndex = lastClearedIndex;

void main() {
  group('ExpenseListExt.snapshot', () {
    final account = _account();
    final start = DateTime(2024, 1, 1);

    test('returns an empty snapshot for an empty list', () {
      final snapshot = <Expense>[].snapshot(
        account,
        start,
        DateTime(2024, 1, 15),
      );

      expect(snapshot, isA<PaycheckSnapshot>());
      expect(snapshot.expenses, isEmpty);
      expect(snapshot.reserve, account.buffer);
      expect(snapshot.due, 0);
      expect(snapshot.requiredBalance, account.buffer);
    });

    test('includes the current period in the reserve floor mid-paycheck', () {
      // Accrual resets the day before Friday payday and grows each week after.
      final annualBill = _expense(
        name: 'Annual bill',
        amount: 366,
        origin: DateTime(2024, 1, 4),
        period: Period.yearly,
        lastClearedIndex: -1,
      );

      final snapshot = [annualBill]
          .snapshot(account, start, DateTime(2024, 1, 5));

      expect(snapshot.reserve, account.buffer);
    });

    test('uses an inclusive start and exclusive end for due dates', () {
      final expense = _expense(
        name: 'Weekly bill',
        amount: 70,
        origin: start,
        period: Period.weekly,
      );

      final beforeDue = [
        expense,
      ].snapshot(account, start, DateTime(2024, 1, 8));
      expect(beforeDue.totalDue, 0);
      expect(beforeDue.reserve, 130);
      expect(beforeDue.due, 0);

      final throughDue = [
        expense,
      ].snapshot(account, start, DateTime(2024, 1, 15));
      expect(throughDue.totalDue, 70);
      expect(throughDue.reserve, 130);
      expect(throughDue.due, 70);
      expect(throughDue.requiredBalance, 200);
      expect(throughDue.expenses.single.nextDue, DateTime(2024, 1, 8));
    });

    test(
      'tracks overdue totals separately and filters them from later views',
      () {
        final overdue = Expense()
          ..name = 'Past bill'
          ..amount = 125
          ..schedule = null;

        final todayView = [
          overdue,
        ].snapshot(account, start, DateTime(2024, 1, 15), includeOverdue: true);
        expect(todayView.totalOverdue, 125);
        expect(todayView.totalDue, 0);
        expect(todayView.expenses.single.expense, same(overdue));

        final futureView = [
          overdue,
        ].snapshot(account, DateTime(2024, 1, 15), DateTime(2024, 1, 22));
        expect(futureView.totalOverdue, 0);
        expect(futureView.expenses, isEmpty);
      },
    );

    test('sorts overdue bills first, then by upcoming due date', () {
      final later = _expense(
        name: 'Later',
        amount: 50,
        origin: DateTime(2024, 1, 3),
        period: Period.weekly,
      );
      final sooner = _expense(
        name: 'Sooner',
        amount: 50,
        origin: DateTime(2024, 1, 2),
        period: Period.weekly,
      );
      final overdue = Expense()
        ..name = 'Overdue'
        ..amount = 40
        ..schedule = null;

      final snapshot = [
        later,
        sooner,
        overdue,
      ].snapshot(account, start, DateTime(2024, 1, 15), includeOverdue: true);

      expect(snapshot.expenses.map((e) => e.expense.name), [
        'Overdue',
        'Sooner',
        'Later',
      ]);
    });
  });

  group('ExpenseListExt.overview', () {
    test('returns an empty overview snapshot for an empty list', () {
      final account = _account();
      final snapshot = <Expense>[].overview(account);

      expect(snapshot, isA<OverviewSnapshot>());
      expect(snapshot.account, same(account));
      expect(snapshot.expenses, isEmpty);
    });

    test('sorts overdue expenses first, then by next due date', () {
      final today = DateTimeExt.today();
      final later = _expense(
        name: 'Later',
        amount: 50,
        origin: today.add(const Duration(days: 4)),
        period: Period.weekly,
        lastClearedIndex: -1,
      );
      final sooner = _expense(
        name: 'Sooner',
        amount: 50,
        origin: today.add(const Duration(days: 2)),
        period: Period.weekly,
        lastClearedIndex: -1,
      );
      final overdue = Expense()
        ..name = 'Overdue'
        ..amount = 40
        ..schedule = null;

      final snapshot = [later, sooner, overdue].overview(_account());

      expect(snapshot.expenses.map((e) => e.expense.name), [
        'Overdue',
        'Sooner',
        'Later',
      ]);
      expect(snapshot.expenses.first.nextDue, today);
    });
  });

  test('calculates required income from reserve and next due amounts', () {
    final account = _account();
    final expense = _expense(
      name: 'Weekly bill',
      amount: 70,
      origin: DateTime(2024, 1, 1),
      period: Period.weekly,
    );
    final current = [
      expense,
    ].snapshot(account, DateTime(2024, 1, 1), DateTime(2024, 1, 15));

    expect(current.reserve, 130);
    expect(current.due, 70);
    expect(current.requiredBalance, 200);
    expect([expense].getRequiredIncome(current, DateTime(2024, 1, 19)), 40);
  });

  test('keeps reserve-only expenses out of the due expenses list', () {
    final account = _account();
    final expense = _expense(
      name: 'Future bill',
      amount: 100,
      origin: DateTime(2024, 1, 10),
      period: Period.monthly,
      lastClearedIndex: -1,
    );

    final snapshot = [
      expense,
    ].snapshot(account, DateTime(2024, 1, 1), DateTime(2024, 1, 5));

    expect(snapshot.reserve, greaterThan(account.buffer));
    expect(snapshot.due, 0);
    expect(
      snapshot.expenses.map((expenseSnapshot) => expenseSnapshot.expense),
      isNot(contains(expense)),
    );
  });

  test('samples 12 paychecks and includes expenses due beyond the sample', () {
    final account = _accountWithPaySchedule(
      origin: DateTime(2024, 1, 5),
      period: Period.weekly,
      buffer: 100,
    );
    final annualBill = _expense(
      name: 'Annual bill',
      amount: 1200,
      origin: DateTime(2024, 1, 1),
      period: Period.yearly,
      lastClearedIndex: 0,
    );

    final snapshot = [
      annualBill,
    ].snapshot(account, DateTime(2024, 8, 1), DateTime(2024, 8, 9));

    // Include the paycheck after the annual due date, which resets the
    // accrued amount outside the 12-paycheck sample window.
    final accruedAtEnd = annualBill.getAccrued(DateTime(2024, 8, 8));
    final accruedAfterDue = annualBill.getAccrued(DateTime(2025, 1, 2));
    expect(
      snapshot.reserve,
      closeTo(account.buffer + accruedAtEnd - accruedAfterDue, 0.000001),
    );
  });

  group('getRequiredIncome paycheck balance invariant', () {
    final start = DateTime(2024, 1, 1);

    void expectInvariant({
      required Period paycheckFrequency,
      required int paycheckPeriods,
      required List<Expense> expenses,
      bool includeOverdue = false,
    }) {
      final account = _accountWithPaySchedule(
        origin: start,
        period: paycheckFrequency,
      );
      final currentStart = account.paySchedule.fromIndex(paycheckPeriods);
      final end = account.paySchedule.fromIndex(paycheckPeriods + 1);
      final nextEnd = account.paySchedule.fromIndex(paycheckPeriods + 2);
      final current = expenses.snapshot(
        account,
        currentStart,
        end,
        includeOverdue: includeOverdue,
      );
      final next = expenses.snapshot(account, end, nextEnd);

      final requiredIncome = expenses.getRequiredIncome(current, nextEnd);
      final dueThisPaycheck = current.totalDue + current.totalOverdue;

      expect(
        current.requiredBalance - dueThisPaycheck + requiredIncome,
        closeTo(next.requiredBalance, 0.000001),
        reason:
            '$paycheckFrequency paycheck, current $currentStart..$end, next $end..$nextEnd',
      );
    }

    test('holds for daily paychecks with weekly bills', () {
      final weekly = _expense(
        name: 'Weekly bill',
        amount: 70,
        origin: DateTime(2023, 12, 25),
        period: Period.weekly,
        lastClearedIndex: -1,
      );

      expectInvariant(
        paycheckFrequency: Period.daily,
        paycheckPeriods: 0,
        expenses: [weekly],
      );
      expectInvariant(
        paycheckFrequency: Period.daily,
        paycheckPeriods: 6,
        expenses: [weekly],
      );
    });

    test('holds for weekly paychecks with weekly and monthly bills', () {
      final weekly = _expense(
        name: 'Weekly bill',
        amount: 70,
        origin: DateTime(2023, 12, 25),
        period: Period.weekly,
        lastClearedIndex: -1,
      );
      final monthly = _expense(
        name: 'Monthly bill',
        amount: 300,
        origin: DateTime(2023, 12, 1),
        period: Period.monthly,
        lastClearedIndex: 0,
      );

      expectInvariant(
        paycheckFrequency: Period.weekly,
        paycheckPeriods: 0,
        expenses: [weekly, monthly],
      );
      expectInvariant(
        paycheckFrequency: Period.weekly,
        paycheckPeriods: 4,
        expenses: [weekly, monthly],
      );
    });

    test(
      'holds for biweekly paychecks with more frequent and yearly bills',
      () {
        final daily = _expense(
          name: 'Daily bill',
          amount: 3,
          origin: DateTime(2023, 12, 31),
          period: Period.daily,
          lastClearedIndex: -1,
        );
        final yearly = _expense(
          name: 'Yearly bill',
          amount: 1200,
          origin: DateTime(2024, 1, 15),
          period: Period.yearly,
          lastClearedIndex: -1,
        );

        expectInvariant(
          paycheckFrequency: Period.biweekly,
          paycheckPeriods: 0,
          expenses: [daily, yearly],
        );
        expectInvariant(
          paycheckFrequency: Period.biweekly,
          paycheckPeriods: 2,
          expenses: [daily, yearly],
        );
      },
    );

    test('holds for monthly paychecks with biweekly and monthly bills', () {
      final biweekly = _expense(
        name: 'Biweekly bill',
        amount: 80,
        origin: DateTime(2023, 12, 18),
        period: Period.biweekly,
        lastClearedIndex: -1,
      );
      final monthly = _expense(
        name: 'Monthly bill',
        amount: 400,
        origin: DateTime(2023, 12, 1),
        period: Period.monthly,
        lastClearedIndex: 0,
      );

      expectInvariant(
        paycheckFrequency: Period.monthly,
        paycheckPeriods: 0,
        expenses: [biweekly, monthly],
      );
      expectInvariant(
        paycheckFrequency: Period.monthly,
        paycheckPeriods: 2,
        expenses: [biweekly, monthly],
      );
    });

    test('holds for yearly paychecks with monthly and yearly bills', () {
      final monthly = _expense(
        name: 'Monthly bill',
        amount: 150,
        origin: DateTime(2023, 12, 1),
        period: Period.monthly,
        lastClearedIndex: 0,
      );
      final yearly = _expense(
        name: 'Yearly bill',
        amount: 1200,
        origin: DateTime(2023, 1, 1),
        period: Period.yearly,
        lastClearedIndex: 0,
      );

      expectInvariant(
        paycheckFrequency: Period.yearly,
        paycheckPeriods: 0,
        expenses: [monthly, yearly],
      );
    });

    test(
      'holds at inclusive/exclusive boundaries and includes overdue once',
      () {
        final dueAtStart = _expense(
          name: 'Due at start',
          amount: 125,
          origin: start,
          period: Period.monthly,
          lastClearedIndex: -1,
        );
        final dueAtEnd = _expense(
          name: 'Due at end',
          amount: 200,
          origin: DateTime(2024, 1, 8),
          period: Period.weekly,
          lastClearedIndex: -1,
        );
        final overdue = Expense()
          ..name = 'Overdue bill'
          ..amount = 50
          ..schedule = null;

        expectInvariant(
          paycheckFrequency: Period.weekly,
          paycheckPeriods: 0,
          expenses: [dueAtStart, dueAtEnd, overdue],
          includeOverdue: true,
        );
      },
    );
  });
}
