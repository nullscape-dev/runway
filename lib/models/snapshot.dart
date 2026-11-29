import 'package:runway/models/account.dart';
import 'package:runway/models/expense_snapshot.dart';

class Snapshot {
  final Account account;
  final List<ExpenseSnapshot> expenses;
  final DateTime start, end;

  final double totalAccrued;
  final double totalDue;
  final double totalOverdue;

  final double floor;

  double get requiredBalance {
    return totalAccrued + totalDue + totalOverdue - floor + account.buffer;
  }

  Snapshot({
    required this.account,
    required this.expenses,
    required this.start,
    required this.end,
    this.totalAccrued = 0,
    this.totalDue = 0,
    this.totalOverdue = 0,
    this.floor = 0,
  });

  static Snapshot empty({
    required Account account,
    required DateTime start,
    required DateTime end,
  }) {
    return Snapshot(account: account, expenses: [], start: start, end: end);
  }
}
