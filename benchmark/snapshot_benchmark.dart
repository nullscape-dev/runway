// Run with: dart run benchmark/snapshot_benchmark.dart
// This command-line benchmark intentionally writes its results to stdout.
// ignore_for_file: avoid_print

import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

const _expenseCount = 32;
const _snapshotCount = 4;

RecurringDate _schedule(DateTime origin, Period period) => RecurringDate()
  ..origin = origin
  ..period = period;

void main() {
  print(
    'Snapshot Benchmark '
    '($_snapshotCount snapshots over $_expenseCount expenses)',
  );
  final today = DateTimeExt.today();
  final account = Account()
    ..name = 'Snapshot benchmark'
    ..income = 2500
    ..buffer = 300
    ..paySchedule = _schedule(today, Period.biweekly);

  final expenses = List<Expense>.generate(_expenseCount, (index) {
    final period = Period.values[index % Period.values.length];
    // Spread schedule origins across dates before and after today so the
    // fixture exercises varied recurrence positions and month boundaries.
    final dayOffset = ((index * 37) % 731) - 365;
    final origin = DateTime(today.year, today.month, today.day + dayOffset);
    final expense = Expense()
      ..name = 'Benchmark expense ${index + 1}'
      ..amount = 25 + (index % 175)
      ..schedule = _schedule(origin, period);
    expense.account.value = account;
    return expense;
  });

  var checksum = 0.0;
  final stopwatch = Stopwatch()..start();
  for (var index = 0; index < _snapshotCount; index++) {
    final start = account.getPaycheckStart(index, referenceDate: today);
    final end = account.getPaycheckEnd(index, referenceDate: today);
    final snapshot = expenses.snapshot(
      account,
      start,
      end,
      includeOverdue: index == 0,
    );
    checksum += snapshot.due + snapshot.reserve + snapshot.expenses.length;
    print('Snapshot $index: ${stopwatch.elapsedMilliseconds}ms');
  }
  stopwatch.stop();

  print(
    '${stopwatch.elapsedMilliseconds} ms total '
    '(${stopwatch.elapsedMicroseconds} µs).',
  );
  // Read the computed results so the measured work has an observable output.
  print('Result checksum: ${checksum.toStringAsFixed(2)}');
}
