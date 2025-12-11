import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_repository.dart';

class Database {
  static final Database _instance = Database._();
  Database._();

  late Isar _isar;
  late ExpenseRepository _expenses;

  static Future<void> init() async {
    await _instance._init();
  }

  Future<void> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open([ExpenseSchema], directory: dir.path);
    _expenses = ExpenseRepository(_isar);
  }

  static ExpenseRepository get expenses => _instance._expenses;
}
