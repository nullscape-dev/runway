import 'package:flutter/material.dart';
import 'package:runway/components/expense_list_item.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/views/expense_view.dart';

class ExpenseList extends StatelessWidget {
  final Snapshot snapshot;

  const ExpenseList({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return snapshot.expenses.isEmpty
        ? _buildEmpty(context)
        : _buildList(context);
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Text(
        'No expenses yet.\nTap + to add one.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          color: AppColors.of(context).textSecondary,
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    DateTime today = DateTimeExt.today();

    return ListView.builder(
      itemCount: snapshot.expenses.length,
      itemBuilder: (context, index) {
        final es = snapshot.expenses[index];
        return ExpenseListItem(
          name: es.expense.name,
          accruedAmount: es.accrued,
          totalAmount: es.expense.amount,
          isDueToday: es.nextDue.isDate(today),
          nextDue: es.nextDue,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ExpenseView(expense: es.expense),
              ),
            );
          },
        );
      },
    );
  }
}
