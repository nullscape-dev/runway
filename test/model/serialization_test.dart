import 'package:flutter_test/flutter_test.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

void main() {
  test('account JSON preserves identity, pay schedule, income, and buffer', () {
    final account = Account()
      ..id = 42
      ..name = 'Savings'
      ..paySchedule = RecurringDate()
      ..income = 2400
      ..buffer = 350;
    account.paySchedule
      ..origin = DateTime(2024, 1, 31)
      ..period = Period.biweekly
      ..stride = 2;

    final restored = Account.fromJson(account.toJson());

    expect(restored.id, 42);
    expect(restored.name, 'Savings');
    expect(restored.income, 2400);
    expect(restored.buffer, 350);
    expect(restored.paySchedule.origin, DateTime(2024, 1, 31));
    expect(restored.paySchedule.period, Period.biweekly);
    expect(restored.paySchedule.stride, 2);
    expect(restored.paySchedule.interval, 2);
  });

  test('expense JSON preserves recurring and payment state', () {
    final account = Account()
      ..id = 42
      ..name = 'Savings'
      ..paySchedule = (RecurringDate()
        ..origin = DateTime(2024, 1, 31)
        ..period = Period.monthly);
    final expense = Expense()
      ..id = 86
      ..name = 'Insurance'
      ..amount = 184.25
      ..schedule = (RecurringDate()
        ..origin = DateTime(2024, 2, 29)
        ..period = Period.yearly
        ..stride = 3)
      ..lastClearedIndex = -3
      ..isClearedManually = true
      ..category = Category.health
      ..account.value = account;

    final restored = Expense.fromJson(expense.toJson())
      ..account.value = account;

    expect(restored.id, 86);
    expect(restored.name, 'Insurance');
    expect(restored.amount, 184.25);
    expect(restored.schedule!.origin, DateTime(2024, 2, 29));
    expect(restored.schedule!.period, Period.yearly);
    expect(restored.schedule!.stride, 3);
    expect(restored.schedule!.interval, 3);
    expect(restored.lastClearedIndex, -3);
    expect(restored.isClearedManually, isTrue);
    expect(restored.category, Category.health);
    expect(restored.account.value!.id, 42);
  });

  test('expense JSON round-trips an overdue bill with no schedule', () {
    final account = Account()
      ..id = 4
      ..name = 'Checking'
      ..paySchedule = (RecurringDate()
        ..origin = DateTime(2024, 1, 1)
        ..period = Period.weekly);
    final expense = Expense()
      ..id = 5
      ..name = 'Past bill'
      ..amount = 90
      ..schedule = null
      ..account.value = account;

    final restored = Expense.fromJson(expense.toJson());

    expect(restored.isOverdue, isTrue);
    expect(restored.name, 'Past bill');
    expect(restored.amount, 90);
  });

  test('unknown category values fall back to none', () {
    expect(Category.parse('not-a-category'), Category.none);
  });

  test('missing and invalid strides compute as interval one', () {
    final scheduleJson = {
      'origin': DateTime(2024, 1, 1).toIso8601String(),
      'period': Period.weekly.name,
    };

    expect(RecurringDate.fromJson(scheduleJson).interval, 1);
    for (final stride in <int?>[null, 0, -2]) {
      final schedule = RecurringDate.fromJson({
        ...scheduleJson,
        'stride': stride,
      });
      expect(schedule.interval, 1);
      expect(schedule.toJson()['stride'], stride);
    }

    final oldIntervalKey = RecurringDate.fromJson({
      ...scheduleJson,
      'interval': 2,
    });
    expect(oldIntervalKey.stride, isNull);
    expect(oldIntervalKey.interval, 1);
  });

  test('account JSON accepts an integer income value', () {
    final account = Account.fromJson({
      'id': 10,
      'name': 'Checking',
      'paySchedule': {
        'origin': DateTime(2024, 1, 1).toIso8601String(),
        'period': Period.biweekly.name,
      },
      'income': 1800,
      'buffer': 250.0,
    });

    expect(account.income, 1800.0);
  });

  test('account JSON accepts an integer buffer value', () {
    final account = Account.fromJson({
      'id': 10,
      'name': 'Checking',
      'paySchedule': {
        'origin': DateTime(2024, 1, 1).toIso8601String(),
        'period': Period.biweekly.name,
      },
      'income': 1800.0,
      'buffer': 250,
    });

    expect(account.buffer, 250.0);
  });

  test('account JSON defaults a missing optional income to zero', () {
    final account = Account.fromJson({
      'id': 10,
      'name': 'Checking',
      'paySchedule': {
        'origin': DateTime(2024, 1, 1).toIso8601String(),
        'period': Period.biweekly.name,
      },
      'buffer': 250.0,
    });

    expect(account.income, 0.0);
  });

  test('expense JSON accepts an integer amount', () {
    final expense = Expense.fromJson({
      'id': 11,
      'name': 'Bill',
      'amount': 45,
      'schedule': {
        'origin': DateTime(2024, 1, 1).toIso8601String(),
        'period': Period.monthly.name,
      },
      'category': 'none',
      'account': 10,
    });

    expect(expense.amount, 45.0);
  });
}
