import 'package:flutter_test/flutter_test.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

RecurringDate _schedule(DateTime origin, Period period) => RecurringDate()
  ..origin = origin
  ..period = period;

Account _account({double income = 1000, double buffer = 100}) => Account()
  ..id = 1
  ..name = 'Checking'
  ..paySchedule = _schedule(DateTime(2024, 1, 5), Period.weekly)
  ..income = income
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

      expect(snapshot.expenses, isEmpty);
      expect(snapshot.requiredBalance, account.buffer);
      expect(snapshot.floor, 0);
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
      expect(beforeDue.totalAccrued, 60);

      final throughDue = [
        expense,
      ].snapshot(account, start, DateTime(2024, 1, 15));
      expect(throughDue.totalDue, 70);
      expect(throughDue.totalAccrued, 60);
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

  test('calculates required income after buffer and accrued floor offsets', () {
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

    expect(current.floor, 30);
    expect(current.requiredBalance, 200);
    expect([expense].getRequiredIncome(current, DateTime(2024, 1, 19)), 40);
  });
}
