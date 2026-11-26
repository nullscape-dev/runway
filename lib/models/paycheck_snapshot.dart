import 'package:runway/models/account.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/snapshot.dart';

class PaycheckSnapshot implements ISnapshot {
  @override
  final Account account;
  @override
  final List<ExpenseSnapshot> expenses;
  final DateTime start, end;

  final double totalAccrued;
  final double totalDue;
  final double totalOverdue;

  final double floor;

  double get requiredBalance {
    return totalAccrued + totalDue + totalOverdue - floor + account.buffer;
  }

  const PaycheckSnapshot({
    required this.account,
    required this.expenses,
    required this.start,
    required this.end,
    this.totalAccrued = 0,
    this.totalDue = 0,
    this.totalOverdue = 0,
    this.floor = 0,
  });

  static PaycheckSnapshot empty({
    required Account account,
    required DateTime start,
    required DateTime end,
  }) {
    return PaycheckSnapshot(
      account: account,
      expenses: [],
      start: start,
      end: end,
    );
  }
}
