import 'package:flutter_test/flutter_test.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

RecurringDate _schedule(DateTime origin, Period period) => RecurringDate()
  ..origin = origin
  ..period = period;

Expense _expense({
  required DateTime origin,
  required Period period,
  int? lastClearedIndex = 0,
  double amount = 700,
}) => Expense()
  ..name = 'Rent'
  ..amount = amount
  ..schedule = _schedule(origin, period)
  ..lastClearedIndex = lastClearedIndex;

void main() {
  group('Expense.nextDue', () {
    final origin = DateTime(2024, 1, 1);

    test('returns an occurrence on the start date', () {
      final expense = _expense(origin: origin, period: Period.weekly);

      expect(expense.nextDue(DateTime(2024, 1, 8)), DateTime(2024, 1, 8));
    });

    test('returns the next occurrence when start is between dates', () {
      final expense = _expense(origin: origin, period: Period.weekly);

      expect(expense.nextDue(DateTime(2024, 1, 10)), DateTime(2024, 1, 15));
    });

    test('skips an occurrence that has already been cleared', () {
      final expense = _expense(
        origin: origin,
        period: Period.weekly,
        lastClearedIndex: 1,
      );

      expect(expense.nextDue(DateTime(2024, 1, 8)), DateTime(2024, 1, 15));
    });

    test('returns start for an overdue expense', () {
      final expense = Expense()
        ..name = 'Past bill'
        ..amount = 125
        ..schedule = null;
      final start = DateTime(2024, 1, 10);

      expect(expense.nextDue(start), start);
    });
  });

  group('Expense calculations', () {
    final origin = DateTime(2024, 1, 1);

    test('accrues linearly through a weekly cycle', () {
      final expense = _expense(origin: origin, period: Period.weekly);

      expect(expense.getAccrued(DateTime(2024, 1, 4)), 300);
      expect(expense.getAccrued(DateTime(2024, 1, 8)), 0);
      expect(expense.getBurnRate(DateTime(2024, 1, 4)), 100);
    });

    test('does not accrue on or before the last cleared occurrence', () {
      final expense = _expense(origin: origin, period: Period.weekly);

      expect(expense.getAccrued(origin), 0);
      expect(expense.getAccrued(DateTime(2023, 12, 31)), 0);
    });

    test('counts due dates in a half-open range after the cleared date', () {
      final expense = _expense(origin: origin, period: Period.weekly);

      expect(
        expense.getDueBetween(DateTime(2024, 1, 1), DateTime(2024, 1, 22)),
        1400,
      );
      expect(
        expense.getDueBetween(DateTime(2024, 1, 8), DateTime(2024, 1, 22)),
        1400,
      );
      expect(
        expense.getDueBetween(DateTime(2024, 1, 8), DateTime(2024, 1, 15)),
        700,
      );
    });

    test('counts only interval occurrences as due dates', () {
      final expense = _expense(origin: origin, period: Period.weekly)
        ..schedule!.stride = 2;

      expect(
        expense.getDueBetween(DateTime(2024, 1, 1), DateTime(2024, 2, 1)),
        1400,
      );
    });

    test('skips cleared dates and excludes a due date at the end', () {
      final expense = _expense(
        origin: origin,
        period: Period.daily,
        lastClearedIndex: 365,
      );
      final next = DateTime(2025, 1, 1);

      expect(expense.nextDue(origin), next);
      expect(expense.isDueBetween(origin, next), isFalse);
      expect(expense.getDueBetween(origin, next), 0);
      expect(expense.isDueBetween(origin, next.tomorrow()), isTrue);
      expect(expense.getDueBetween(origin, next.tomorrow()), 700);
    });

    test('defaults to today and detects zero-amount bills', () {
      final today = DateTimeExt.today();
      final expense = _expense(
        origin: today,
        period: Period.weekly,
        lastClearedIndex: null,
        amount: 0,
      );

      expect(expense.isDueBetween(today.yesterday(), today), isFalse);
      expect(expense.isDueBetween(today, today.tomorrow()), isTrue);
      expect(expense.getDueBetween(today, today.tomorrow()), 0);
    });

    test('counts month ends through a leap day and respects a timed end', () {
      final expense = _expense(
        origin: DateTime(2024, 1, 31),
        period: Period.monthly,
      );
      final start = DateTime(2024, 2, 29, 12);
      final end = DateTime(2024, 3, 31);

      expect(expense.getDueBetween(start, end), 700);
      expect(expense.getDueBetween(start, DateTime(2024, 3, 31, 1)), 1400);
      expect(expense.isDueBetween(end, end), isFalse);
      expect(expense.getDueBetween(end, start), 0);
    });

    test('uses the configured monthly day rate for burn rate', () {
      final expense = _expense(
        origin: origin,
        period: Period.monthly,
        amount: 304.4,
      );

      expect(expense.getBurnRate(origin), closeTo(10, 0.000001));
    });

    test('burn rate uses the interval-adjusted average cycle length', () {
      final expense = _expense(
        origin: origin,
        period: Period.weekly,
        amount: 140,
      )..schedule!.stride = 2;

      expect(expense.getBurnRate(origin), 10);
    });

    test('divides a monthly expense across four or five weekly paychecks', () {
      final paySchedule = _schedule(DateTime(2024, 1, 1), Period.weekly);
      final account = Account()..paySchedule = paySchedule;
      final expense = _expense(
        origin: DateTime(2024, 1, 1),
        period: Period.monthly,
        amount: 1000,
      )..account.value = account;

      expect(expense.getPaycheckRate(DateTime(2024, 1, 15)), 200);
      expect(expense.getPaycheckRate(DateTime(2024, 2, 15)), 250);
    });

    test(
      'divides a monthly expense across two or three biweekly paychecks',
      () {
        final paySchedule = _schedule(DateTime(2024, 1, 1), Period.biweekly);
        final account = Account()..paySchedule = paySchedule;
        final expense = _expense(
          origin: DateTime(2024, 1, 1),
          period: Period.monthly,
          amount: 1200,
        )..account.value = account;

        expect(expense.getPaycheckRate(DateTime(2024, 1, 15)), 400);
        expect(expense.getPaycheckRate(DateTime(2024, 2, 15)), 600);
      },
    );

    test('divides a monthly expense across one monthly paycheck', () {
      final paySchedule = _schedule(DateTime(2024, 1, 15), Period.monthly);
      final account = Account()..paySchedule = paySchedule;
      final expense = _expense(
        origin: DateTime(2024, 1, 1),
        period: Period.monthly,
        amount: 1200,
      )..account.value = account;

      expect(expense.getPaycheckRate(DateTime(2024, 1, 15)), 1200);
      expect(expense.getPaycheckRate(DateTime(2024, 2, 15)), 1200);
      expect(expense.getPaycheckRate(DateTime(2024, 3, 15)), 1200);
    });

    test('counts interval-based bill and paycheck occurrences', () {
      final paySchedule = _schedule(DateTime(2024, 1, 1), Period.weekly)
        ..stride = 2;
      final account = Account()..paySchedule = paySchedule;
      final expense = _expense(
        origin: DateTime(2024, 1, 1),
        period: Period.monthly,
        amount: 1000,
      )..schedule!.stride = 2;
      expense.account.value = account;

      expect(expense.getPaycheckRate(DateTime(2024, 2, 1)), 200);
    });

    test(
      'multiplies by weekly expenses when the paycheck cycle is monthly',
      () {
        final paySchedule = _schedule(DateTime(2024, 1, 1), Period.monthly);
        final account = Account()..paySchedule = paySchedule;
        final expense = _expense(
          origin: DateTime(2024, 1, 1),
          period: Period.weekly,
          amount: 100,
        )..account.value = account;

        expect(expense.getPaycheckRate(DateTime(2024, 1, 15)), 500);
        expect(expense.getPaycheckRate(DateTime(2024, 2, 15)), 400);
      },
    );

    test('multiplies a weekly expense across a biweekly paycheck', () {
      final paySchedule = _schedule(DateTime(2024, 1, 4), Period.biweekly);
      final account = Account()..paySchedule = paySchedule;
      final expense = _expense(
        origin: DateTime(2024, 1, 1),
        period: Period.weekly,
        amount: 100,
      )..account.value = account;

      expect(expense.getPaycheckRate(DateTime(2024, 1, 8)), 200);
    });

    test('divides a biweekly expense across two weekly paychecks', () {
      final paySchedule = _schedule(DateTime(2024, 1, 4), Period.weekly);
      final account = Account()..paySchedule = paySchedule;
      final expense = _expense(
        origin: DateTime(2024, 1, 1),
        period: Period.biweekly,
        amount: 1000,
      )..account.value = account;

      expect(expense.getPaycheckRate(DateTime(2024, 1, 10)), 500);
    });

    test('returns zero paycheck rate for an overdue expense', () {
      final expense = Expense()
        ..name = 'Past bill'
        ..amount = 125
        ..schedule = null;

      expect(expense.getPaycheckRate(DateTime(2024, 1, 10)), 0);
    });

    test('overdue expenses are not accrued and remain due once', () {
      final expense = Expense()
        ..name = 'Past bill'
        ..amount = 125
        ..schedule = null;

      expect(expense.getAccrued(DateTime(2024, 1, 10)), 0);
      expect(expense.getBurnRate(DateTime(2024, 1, 10)), 0);
      expect(expense.isDueBetween(origin, origin), isTrue);
      expect(expense.getDueBetween(origin, origin), 125);
      expect(
        expense.getDueBetween(DateTime(2024, 1, 1), DateTime(2024, 1, 2)),
        125,
      );
    });
  });

  group('Expense clearing', () {
    test('clear, unclear, and reset move the occurrence index predictably', () {
      final today = DateTimeExt.today();
      final expense = _expense(origin: today, period: Period.weekly)
        ..lastClearedIndex = null;

      expense.clear();
      expect(expense.lastClearedIndex, 0);

      expense.unclear();
      expect(expense.lastClearedIndex, -1);

      expense.isClearedManually = true;
      expense.resetCleared();
      expect(expense.lastClearedIndex, -1);

      expense.isClearedManually = false;
      expense.resetCleared();
      expect(expense.lastClearedIndex, isNull);
    });

    test(
      'clear advances a stale index to the next occurrence after its date',
      () {
        final origin = DateTime(2024, 1, 1);
        final expense = _expense(
          origin: origin,
          period: Period.weekly,
          lastClearedIndex: 1,
        );

        expense.clear(date: DateTime(2024, 1, 24));

        expect(expense.lastClearedIndex, 4);
      },
    );

    test('clearNext advances an existing index by one occurrence', () {
      final expense = _expense(
        origin: DateTime(2024, 1, 1),
        period: Period.weekly,
        lastClearedIndex: -2,
      );

      expense.clearNext();

      expect(expense.lastClearedIndex, -1);
    });

    test(
      'clearNext advances one logical occurrence for interval schedules',
      () {
        final expense = _expense(
          origin: DateTime(2024, 1, 1),
          period: Period.weekly,
          lastClearedIndex: 0,
        )..schedule!.stride = 2;

        expense.clearNext();

        expect(expense.lastClearedIndex, 1);
        expect(expense.lastCleared, DateTime(2024, 1, 15));
      },
    );

    test('overdue generation copies the bill and stops at today', () {
      final today = DateTimeExt.today();
      final schedule = _schedule(today, Period.weekly);
      final account = Account()
        ..id = 7
        ..name = 'Checking'
        ..paySchedule = schedule
        ..income = 0
        ..buffer = 0;
      final expense = _expense(
        origin: today,
        period: Period.weekly,
        lastClearedIndex: -2,
      )..account.value = account;

      final overdue = expense.tryCreateOverdueExpense();

      expect(overdue, isNotNull);
      expect(overdue!.isOverdue, isTrue);
      expect(overdue.name, expense.name);
      expect(overdue.amount, expense.amount);
      expect(overdue.account.value, same(account));
      expect(expense.lastClearedIndex, -2);

      expense.lastClearedIndex = -1;
      expect(expense.tryCreateOverdueExpense(), isNull);
    });

    test(
      'unclearing an overdue occurrence does not clear the next occurrence',
      () {
        final today = DateTimeExt.today();
        final expense = _expense(
          origin: today,
          period: Period.weekly,
          lastClearedIndex: -1,
        );

        final overdue = expense.unclearAndCreateOverdueExpense();

        expect(overdue, isNotNull);
        expect(overdue!.isOverdue, isTrue);
        expect(expense.lastClearedIndex, -1);
      },
    );

    test('overdue expenses reject clear and unclear operations', () {
      final expense = Expense()
        ..name = 'Past bill'
        ..amount = 125
        ..schedule = null;

      expect(expense.clear, throwsStateError);
      expect(expense.unclear, throwsStateError);
      expect(expense.resetCleared, throwsStateError);
      expect(expense.tryCreateOverdueExpense, throwsStateError);
    });
  });
}
