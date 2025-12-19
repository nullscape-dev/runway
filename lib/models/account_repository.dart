import 'package:isar/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/repository.dart';

class AccountRepository extends Repository<Account> {
  AccountRepository(super.isar);

  @override
  Future<List<Account>> all() async {
    return await isar.accounts.where().findAll();
  }

  @override
  Future<int> count() async {
    return await isar.accounts.count();
  }

  @override
  Account build(_) {
    return create();
  }

  Account create() {
    RecurringDate schedule = RecurringDate()
      ..origin = DateTimeExt.today()
      ..period = Period.monthly;
    return Account()
      ..name = 'Checking'
      ..paySchedule = schedule;
  }

  @override
  Future<void> delete(int id) async {
    await isar.writeTxn(() async {
      await isar.accounts.delete(id);
    });
  }

  @override
  Future<Account?> get(Id id) async {
    return await isar.accounts.get(id);
  }

  @override
  Future<void> save(Account account) async {
    await isar.writeTxn(() async {
      await isar.accounts.put(account);
    });
  }

  @override
  Stream<List<Account>> watch() {
    return isar.accounts.where().watch(fireImmediately: true);
  }

  Future<bool> isEmpty() async {
    return await count() == 0;
  }
}
