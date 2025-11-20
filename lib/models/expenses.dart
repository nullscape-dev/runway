import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

class Expenses {
  static final Expenses _instance = Expenses._();
  Expenses._();

  late Isar isar;

  static Future<void> init() async {
    await _instance._init();
  }

  Future<void> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open([ExpenseSchema], directory: dir.path);
  }

  /// Creates an expense with sensible defaults.
  static Expense create() {
    RecurringDate schedule = RecurringDate()
      ..origin = DateTimeExt.today()
      ..frequency = Period.monthly;
    return Expense()
      ..name = ''
      ..amount = 0.0
      ..schedule = schedule;
  }

  /// Gets all expenses.
  static Future<List<Expense>> all() async {
    return await _instance.isar.expenses.where().findAll();
  }

  /// Gets an expense by ID.
  static Future<Expense?> get(Id id) async {
    return await _instance.isar.expenses.get(id);
  }

  /// Saves an expense.
  static Future<void> save(Expense expense) async {
    await _instance.isar.writeTxn(() async {
      await _instance.isar.expenses.put(expense);
    });
  }

  /// Deletes an expense.
  static Future<void> delete(int id) async {
    await _instance.isar.writeTxn(() async {
      await _instance.isar.expenses.delete(id);
    });
  }

  /// Watches all expenses for changes.
  static Stream<List<Expense>> watch() {
    return _instance.isar.expenses.where().watch(fireImmediately: true);
  }
}
