import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/expense_modal.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';

sealed class ExpenseManager {
  static Future<void> edit(BuildContext context, Expense expense) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      builder: (context) => ExpenseModal(
        expense: expense,
        onDelete: () => delete(expense),
        onClear: () => clear(expense),
        onUnclear: () => unclear(expense),
      ),
    );
  }

  static Future<void> createAndEdit(BuildContext context) async {
    return await edit(
      context,
      Database.expenses.create(context.read<AccountState>().current),
    );
  }

  static Future<void> delete(Expense expense) async {
    await Database.expenses.delete(expense.id);
  }

  static Future<void> clear(Expense expense) async {
    if (expense.isOverdue) {
      await Database.expenses.delete(expense.id);
    } else {
      expense.clear();
      await Database.expenses.save(expense);
    }
  }

  static Future<void> unclear(Expense expense) async {
    expense.unclear();
    Expense? overdue = expense.tryCreateOverdueExpense();
    if (overdue != null) {
      await Database.expenses.save(overdue);
      expense.clear();
    }

    await Database.expenses.save(expense);
  }
}
