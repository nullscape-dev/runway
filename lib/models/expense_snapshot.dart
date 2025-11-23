import 'package:runway/models/expense.dart';

class ExpenseSnapshot {
  final Expense expense;
  final DateTime periodStart, periodEnd;
  final DateTime nextDue;
  final double accrued;
  final double due;

  ExpenseSnapshot({
    required this.expense,
    required this.periodStart,
    required this.periodEnd,
    required this.nextDue,
    required this.accrued,
    required this.due,
  });
}
