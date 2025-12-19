import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:provider/provider.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/repository.dart';

class ExpenseRepository extends Repository<Expense> {
  ExpenseRepository(super.isar);

  /// Creates an expense with sensible defaults.
  @override
  Expense build(BuildContext context) {
    RecurringDate schedule = RecurringDate()
      ..origin = DateTimeExt.today()
      ..period = Period.monthly;
    return Expense()
      ..name = ''
      ..amount = 0.0
      ..schedule = schedule
      ..account.value = context.read<AccountState>().current;
  }

  /// Gets all expenses.
  @override
  Future<List<Expense>> all() async {
    return await isar.expenses.where().findAll();
  }

  /// Gets an expense by ID.
  @override
  Future<Expense?> get(Id id) async {
    return await isar.expenses.get(id);
  }

  /// Saves an expense.
  @override
  Future<void> save(Expense expense) async {
    await isar.writeTxn(() async {
      await isar.expenses.put(expense);
    });
  }

  /// Deletes an expense.
  @override
  Future<void> delete(int id) async {
    await isar.writeTxn(() async {
      await isar.expenses.delete(id);
    });
  }

  /// Watches all expenses for changes.
  @override
  Stream<List<Expense>> watch() {
    return isar.expenses.where().watch(fireImmediately: true);
  }

  @override
  Future<int> count() async {
    return await isar.expenses.count();
  }
}
