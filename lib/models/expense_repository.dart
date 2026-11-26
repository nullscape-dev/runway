import 'package:material_ui/material_ui.dart';
import 'package:isar_community/isar.dart';
import 'package:provider/provider.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

class ExpenseRepository {
  final Isar _isar;

  ExpenseRepository(this._isar);

  /// Creates an expense with sensible defaults.
  Expense create(BuildContext context) {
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
  Future<List<Expense>> all() async {
    return await _isar.expenses.where().findAll();
  }

  /// Gets all expenses in an account.
  Future<List<Expense>> inAccount(int accountId) async {
    return await _isar.expenses
        .filter()
        .account((q) => q.idEqualTo(accountId))
        .findAll();
  }

  /// Gets an expense by ID.
  Future<Expense?> get(Id id) async {
    return await _isar.expenses.get(id);
  }

  /// Saves an expense.
  Future<void> save(Expense expense) async {
    await _isar.writeTxn(() async {
      await _isar.expenses.put(expense);
      await expense.account.save();
    });
  }

  /// Deletes an expense.
  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.expenses.delete(id);
    });
  }

  /// Watches all expenses for changes.
  Stream<List<Expense>> watch() {
    return _isar.expenses.where().watch(fireImmediately: true);
  }

  Stream<List<Expense>> watchInAccount(int accountId) {
    return _isar.expenses
        .filter()
        .account((q) => q.idEqualTo(accountId))
        .watch(fireImmediately: true);
  }

  Future<int> count() async {
    return await _isar.expenses.count();
  }

  Future<void> processOverdueExpenses() async {
    final expenses = await all();
    for (final expense in expenses) {
      await expense.account.load();
    }

    await _isar.writeTxn(() => processOverdueExpensesInTransaction(expenses));
  }

  /// Processes overdue expenses inside the caller's active write transaction.
  Future<void> processOverdueExpensesInTransaction(
    List<Expense> expenses,
  ) async {
    for (Expense expense in expenses) {
      if (!expense.isClearedManually) continue;

      Expense? overdue;
      while ((overdue = expense.tryCreateOverdueExpense()) != null) {
        expense.clearNext();
        await _isar.expenses.put(overdue!);
        await overdue.account.save();
        await _isar.expenses.put(expense);
        await expense.account.save();
      }
    }
  }
}
