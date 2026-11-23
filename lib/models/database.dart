import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_repository.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_repository.dart';

class Database {
  static final Database _instance = Database._();
  Database._();

  late Isar _isar;
  late ExpenseRepository _expenses;
  late AccountRepository _accounts;

  Future<void> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open([
      ExpenseSchema,
      AccountSchema,
    ], directory: dir.path);

    _expenses = ExpenseRepository(_isar);
    _accounts = AccountRepository(_isar);
  }

  static Isar get isar => _instance._isar;
  static ExpenseRepository get expenses => _instance._expenses;
  static AccountRepository get accounts => _instance._accounts;

  static Future<void> init() async {
    await _instance._init();
  }

  /// Exports the entire database to a JSON string.
  static Future<String> exportJson() async {
    final accounts = await Database.accounts.all();
    final expenses = await Database.expenses.all();

    final data = {
      'accounts': accounts.map((e) => e.toJson()).toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
    };

    return jsonEncode(data);
  }

  /// Imports a [json] string to the database.
  static Future<void> importJson(String json) async {
    final data = jsonDecode(json) as Map<String, dynamic>;
    final accounts = (data['accounts'] as List)
        .map((e) => Account.fromJson(e))
        .toList();

    final expenseData = data['expenses'] as List;
    final expenses = expenseData.map((e) => Expense.fromJson(e)).toList();

    await isar.writeTxn(() async {
      await isar.clear();

      await isar.accounts.putAll(accounts);
      await isar.expenses.putAll(expenses);

      for (int i = 0; i < expenses.length; i++) {
        final expense = expenses[i];
        final accountId = expenseData[i]['account'];

        expense.account.value = accounts.firstWhere((e) => e.id == accountId);
        await expense.account.save();
      }

      await Database.expenses.processOverdueExpensesInTransaction(expenses);
    });
  }
}
