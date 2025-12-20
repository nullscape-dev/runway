import 'package:runway/models/account.dart';
import 'package:runway/models/expense_snapshot.dart';

class Snapshot {
  final Account account;
  final List<ExpenseSnapshot> expenses;
  final DateTime start, end;

  final double totalAccrued;
  final double totalDue;

  final double floor;

  double get requiredBalance {
    return totalAccrued + totalDue - floor + account.buffer;
  }

  Snapshot({
    required this.account,
    required this.expenses,
    required this.start,
    required this.end,
    required this.totalAccrued,
    required this.totalDue,
    required this.floor,
  });

  static Snapshot empty({
    required Account account,
    required DateTime start,
    required DateTime end,
  }) {
    return Snapshot(
      account: account,
      expenses: [],
      start: start,
      end: end,
      totalAccrued: 0,
      totalDue: 0,
      floor: 0,
    );
  }
}
