import 'package:runway/models/expense.dart';

class ExpenseSnapshot {
  final Expense expense;
  final DateTime nextDue;

  ExpenseSnapshot({required this.expense, required this.nextDue});
}
