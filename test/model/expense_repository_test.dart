import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_repository.dart';
import 'package:runway/models/recurring_date.dart';
import 'isar_test_support.dart';

void main() {
  late Directory directory;
  late Isar isar;
  late ExpenseRepository repository;
  late Account account;

  setUpAll(initializeIsarForTests);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('runway_isar_test_');
    isar = await Isar.open(
      [AccountSchema, ExpenseSchema],
      directory: directory.path,
      name: 'repository_${DateTime.now().microsecondsSinceEpoch}',
      inspector: false,
    );
    repository = ExpenseRepository(isar);
    final paySchedule = RecurringDate()
      ..origin = DateTimeExt.today()
      ..period = Period.weekly;
    account = Account()
      ..name = 'Checking'
      ..paySchedule = paySchedule
      ..income = 1200
      ..buffer = 100;
    await isar.writeTxn(() async {
      await isar.accounts.put(account);
    });
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test(
    'saves, queries by account, counts, and deletes linked expenses',
    () async {
      final expense = Expense()
        ..name = 'Internet'
        ..amount = 80
        ..schedule = (RecurringDate()
          ..origin = DateTimeExt.today()
          ..period = Period.monthly)
        ..account.value = account;

      await repository.save(expense);

      expect(await repository.count(), 1);
      expect(await repository.get(expense.id), isNotNull);
      final found = await repository.inAccount(account.id);
      expect(found, hasLength(1));
      expect(found.single.id, expense.id);
      expect(found.single.account.value!.id, account.id);

      await repository.delete(expense.id);
      expect(await repository.count(), 0);
    },
  );

  test('processes manual overdue occurrences and is idempotent', () async {
    final expense = Expense()
      ..name = 'Phone'
      ..amount = 65
      ..schedule = (RecurringDate()
        ..origin = DateTimeExt.today()
        ..period = Period.weekly)
      ..lastClearedIndex = -2
      ..isClearedManually = true
      ..account.value = account;
    await repository.save(expense);

    await repository.processOverdueExpenses();

    final saved = await repository.inAccount(account.id);
    expect(saved, hasLength(2));
    expect(saved.where((item) => item.isOverdue), hasLength(1));
    expect(saved.singleWhere((item) => !item.isOverdue).lastClearedIndex, -1);

    await repository.processOverdueExpenses();
    expect(await repository.count(), 2);
  });
}
