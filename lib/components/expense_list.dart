import 'package:flutter/material.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/expense_list_item.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class ExpenseList extends StatelessWidget {
  final Snapshot snapshot;
  final void Function(Expense expense) onExpenseTap;
  final void Function(Expense expense) onExpenseDismiss;

  final String emptyText;
  final bool showAddButton;

  const ExpenseList({
    super.key,
    required this.snapshot,
    required this.onExpenseTap,
    required this.onExpenseDismiss,
    required this.emptyText,
    required this.showAddButton,
  });

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        children: [
          const SizedBox(height: AppTheme.spacingXXS),
          Text(
            emptyText,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: AppTheme.fontSizeXL),
          ),
          const SizedBox(height: AppTheme.spacingM),
          if (showAddButton)
            ElevatedButton(
              onPressed: () => onExpenseTap(Database.expenses.create(context)),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all<Color>(
                  AppColors.positive,
                ),
              ),
              child: const Text(
                'Add a Bill',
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
            key: Key(es.expense.id.toString()),
            name: es.expense.name,
            accruedAmount: es.accrued,
            totalAmount: es.expense.amount,
            isOverdue: es.expense.isOverdue,
            isDueToday: es.nextDue.isDate(today),
            nextDue: es.nextDue,
            isFirst: index == 0,
            onTap: () => onExpenseTap(es.expense),
            onDismiss: () => onExpenseDismiss(es.expense),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ContentSheet(
      child: snapshot.expenses.isEmpty
          ? _buildEmpty(context)
          : _buildList(context),
    );
  }
}
