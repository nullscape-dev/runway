import 'package:runway/models/account.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/snapshot.dart';

class PaycheckSnapshot implements ISnapshot {
  @override
  final Account account;
  @override
  final List<ExpenseSnapshot> expenses;
  final DateTime start, end;

  final double reserve;
  final double totalDue;
  final double totalOverdue;

  double get due => totalDue + totalOverdue;

  double get requiredBalance {
    return reserve + due;
  }

  const PaycheckSnapshot({
    required this.account,
    required this.expenses,
    required this.start,
    required this.end,
    this.reserve = 0,
    this.totalDue = 0,
    this.totalOverdue = 0,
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
      reserve: account.buffer,
    );
  }
}
