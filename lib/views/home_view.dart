import 'package:flutter/material.dart';
import 'package:runway/components/expense_list_item.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expenses.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/currency.dart';
import 'package:runway/utils/paycheck.dart';
import 'package:runway/views/settings_view.dart';
import 'expense_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Runway'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsView()),
              );
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              final newExpense = Expenses.create();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExpenseView(expense: newExpense),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Expense>>(
        stream: Expenses.watch(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final today = DateTimeExt.today();
          final paycheck = Paycheck.findAfter(today);
          final expenses = snapshot.data!.snapshot(today, paycheck);

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppTheme.spacingXL),
                color: AppColors.accentTeal,
                child: Column(
                  children: [
                    Text(
                      'Required Balance',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeL,
                        color: AppColorsDark.textSecondary,
                      ),
                    ),
                    Text(
                      Currency.formatInt(expenses.requiredBalance.ceil()),
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXXXL,
                        fontWeight: AppTheme.fontWeightBold,
                        color: AppColorsDark.textPrimary,
                      ),
                    ),
                    SizedBox(height: AppTheme.spacingL),
                    Text(
                      'Due This Paycheck: ${Currency.format(expenses.totalDue)}',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeL,
                        color: AppColorsDark.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Expense list
              Expanded(
                child: expenses.expenses.isEmpty
                    ? Center(
                        child: Text(
                          'No expenses yet.\nTap + to add one.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: expenses.expenses.length,
                        itemBuilder: (context, index) {
                          final es = expenses.expenses[index];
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
                                  builder: (context) =>
                                      ExpenseView(expense: es.expense),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
