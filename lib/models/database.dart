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

  static Future<void> init() async {
    await _instance._init();
  }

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
}
