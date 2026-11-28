import 'package:isar_community/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

class AccountRepository {
  final Isar _isar;

  AccountRepository(this._isar);

  Future<List<Account>> all() async {
    return await _isar.accounts.where().findAll();
  }

  Future<int> count() async {
    return await _isar.accounts.count();
  }

  Account create() {
    RecurringDate schedule = RecurringDate()
      ..origin = DateTimeExt.today()
      ..period = Period.monthly;
    return Account()
      ..name = 'Checking'
      ..paySchedule = schedule;
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      final expenses = await _isar.expenses
          .filter()
          .account((q) => q.idEqualTo(id))
          .findAll();
      await _isar.expenses.deleteAll(
        expenses.map((expense) => expense.id).toList(),
      );
      await _isar.accounts.delete(id);
    });
  }

  Future<Account?> get(Id id) async {
    return await _isar.accounts.get(id);
  }

  Future<void> save(Account account) async {
    await _isar.writeTxn(() async {
      await _isar.accounts.put(account);
    });
  }

  Stream<List<Account>> watch() {
    return _isar.accounts.where().watch(fireImmediately: true);
  }

  Future<bool> isEmpty() async {
    return await count() == 0;
  }
}
