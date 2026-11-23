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
      ..period = Period.biweekly;

    final restored = Account.fromJson(account.toJson());

    expect(restored.id, 42);
    expect(restored.name, 'Savings');
    expect(restored.income, 2400);
    expect(restored.buffer, 350);
    expect(restored.paySchedule.origin, DateTime(2024, 1, 31));
    expect(restored.paySchedule.period, Period.biweekly);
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
        ..period = Period.yearly)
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
