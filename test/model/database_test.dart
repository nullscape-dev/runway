import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

import 'isar_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory documentsDirectory;
  late Account account;

  setUpAll(() async {
    await initializeIsarForTests();
    documentsDirectory = await Directory.systemTemp.createTemp(
      'runway_database_test_',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return documentsDirectory.path;
          }
          throw MissingPluginException('Unexpected method: ${call.method}');
        });
    await Database.init();
  });

  setUp(() async {
    await Database.isar.writeTxn(() async {
      await Database.isar.clear();
    });

    final today = DateTimeExt.today();
    account = Account()
      ..name = 'Existing account'
      ..paySchedule = (RecurringDate()
        ..origin = today
        ..period = Period.biweekly
        ..stride = 2)
      ..income = 1800
      ..buffer = 250;
    await Database.accounts.save(account);
  });

  tearDownAll(() async {
    await Database.isar.close(deleteFromDisk: true);
    await documentsDirectory.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
  });

  test(
    'export and import round-trip account, bill, schedule, and relation',
    () async {
      final today = DateTimeExt.today();
      final expense = Expense()
        ..name = 'Power'
        ..amount = 92.75
        ..schedule = (RecurringDate()
          ..origin = today
          ..period = Period.monthly
          ..stride = 3)
        ..lastClearedIndex = -1
        ..isClearedManually = true
        ..account.value = account;
      await Database.expenses.save(expense);

      final backup = await Database.exportJson();

      account.name = 'Mutated before restore';
      await Database.accounts.save(account);
      await Database.importJson(backup);

      final restoredAccount = (await Database.accounts.all()).single;
      final restoredExpense = (await Database.expenses.all()).single;
      expect(restoredAccount.name, 'Existing account');
      expect(restoredAccount.income, 1800);
      expect(restoredAccount.buffer, 250);
      expect(restoredAccount.paySchedule.period, Period.biweekly);
      expect(restoredAccount.paySchedule.stride, 2);
      expect(restoredExpense.name, 'Power');
      expect(restoredExpense.amount, 92.75);
      expect(restoredExpense.schedule!.period, Period.monthly);
      expect(restoredExpense.schedule!.stride, 3);
      expect(restoredExpense.lastClearedIndex, -1);
      expect(restoredExpense.isClearedManually, isTrue);
      expect(restoredExpense.account.value!.id, restoredAccount.id);
    },
  );

  test('malformed JSON is rejected without clearing existing data', () async {
    await expectLater(Database.importJson('{invalid'), throwsFormatException);

    expect((await Database.accounts.all()).single.name, 'Existing account');
    expect(await Database.expenses.count(), 0);
  });

  test('unresolved account links roll back the database replacement', () async {
    final importedAccount = Account()
      ..id = 101
      ..name = 'Imported account'
      ..paySchedule = (RecurringDate()
        ..origin = DateTimeExt.today()
        ..period = Period.weekly)
      ..income = 900
      ..buffer = 100;
    final backup = jsonEncode({
      'accounts': [importedAccount.toJson()],
      'expenses': [
        {
          'id': 202,
          'name': 'Orphaned bill',
          'amount': 45.0,
          'schedule': {
            'origin': DateTimeExt.today().toIso8601String(),
            'period': Period.weekly.name,
          },
          'isClearedManually': false,
          'category': 'none',
          'account': 999,
        },
      ],
    });

    await expectLater(Database.importJson(backup), throwsA(anything));

    expect((await Database.accounts.all()).single.name, 'Existing account');
    expect(await Database.expenses.count(), 0);
  });

  test(
    'rejecting a manual bill without a cleared index preserves current data',
    () async {
      final importedAccount = Account()
        ..id = 101
        ..name = 'Imported account'
        ..paySchedule = (RecurringDate()
          ..origin = DateTimeExt.today()
          ..period = Period.weekly)
        ..income = 900
        ..buffer = 100;
      final importedExpense = {
        'id': 202,
        'name': 'Manual bill missing its index',
        'amount': 45.0,
        'schedule': {
          'origin': DateTimeExt.today().toIso8601String(),
          'period': Period.weekly.name,
        },
        'isClearedManually': true,
        'category': 'none',
        'account': importedAccount.id,
      };
      final backup = jsonEncode({
        'accounts': [importedAccount.toJson()],
        'expenses': [importedExpense],
      });

      await expectLater(Database.importJson(backup), throwsA(anything));

      // A failure while processing imported expenses must roll back the
      // replacement and leave the existing account intact.
      expect((await Database.accounts.all()).single.name, 'Existing account');
      expect(await Database.expenses.count(), 0);
    },
  );
}
