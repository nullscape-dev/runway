import 'package:runway/models/account.dart';
import 'package:runway/models/expense_snapshot.dart';

abstract interface class ISnapshot {
  Account get account;
  List<ExpenseSnapshot> get expenses;
}

class OverviewSnapshot implements ISnapshot {
  @override
  final Account account;
  @override
  final List<ExpenseSnapshot> expenses;

  const OverviewSnapshot({required this.account, required this.expenses});
}
