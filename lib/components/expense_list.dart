import 'package:flutter/material.dart';
import 'package:runway/components/expense_list_item.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expenses.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/views/expense_view.dart';

class ExpenseList extends StatelessWidget {
  final Snapshot snapshot;

  const ExpenseList({super.key, required this.snapshot});

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        children: [
          Text(
            'Ready for peace of mind?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: AppTheme.fontSizeXL),
          ),
          const SizedBox(height: AppTheme.spacingS),
          ElevatedButton(
            onPressed: () => _editExpense(context, Expenses.create()),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all<Color>(
                AppColors.positive,
              ),
            ),
            child: const Text(
              'Add an Expense',
              style: TextStyle(color: AppColorsDark.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    DateTime today = DateTimeExt.today();

    return SafeArea(
      child: ListView.builder(
        itemCount: snapshot.expenses.length,
        itemBuilder: (context, index) {
          final es = snapshot.expenses[index];
          return ExpenseListItem(
            name: es.expense.name,
            accruedAmount: es.accrued,
            totalAmount: es.expense.amount,
            isDueToday: es.nextDue.isDate(today),
            nextDue: es.nextDue,
            onTap: () => _editExpense(context, es.expense),
          );
        },
      ),
    );
  }

  void _editExpense(BuildContext context, Expense expense) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ExpenseView(expense: expense)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.spacingM),
        ),
      ),
      child: snapshot.expenses.isEmpty
          ? _buildEmpty(context)
          : _buildList(context),
    );
  }
}
