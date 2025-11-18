import 'package:flutter/material.dart';
import 'package:runway/components/expense_list_item.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expenses.dart';
import 'package:runway/models/settings.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/currency.dart';
import 'package:runway/utils/date_util.dart';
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

          final expenses = snapshot.data!;
          final today = DateUtil.today();

          // Calculate minimum
          double expenseFloor = double.infinity;
          for (Expense expense0 in expenses) {
            DateTime target = expense0
                .findDueDate(DateUtil.today())
                .add(Duration(days: 1));
            double total = expenses.fold<double>(
              0.0,
              (sum, expense) => sum + expense.getAccrued(target),
            );
            if (total < expenseFloor) {
              expenseFloor = total;
            }
          }

          // Calculate next paycheck.
          DateTime paycheck = today;
          if (AppSettings.payFrequency != Frequency.daily) {
            paycheck = DateUtil.findNextDate(
              today,
              AppSettings.payStartDate,
              AppSettings.payFrequency,
            );
            if (paycheck == today) {
              paycheck = DateUtil.getNextDateFromPrevious(
                paycheck,
                AppSettings.payFrequency,
              );
            }
          }

          // Pre-calculate all values
          final expenseData = expenses.map((expense) {
            final nextDue = DateUtil.findNextDate(
              today,
              expense.startDate,
              expense.frequency,
            );
            return {
              'expense': expense,
              'accrued': AppSettings.payFrequency == Frequency.daily
                  ? expense.getAccrued(today)
                  : expense.getAccruedBetween(today, paycheck),
              'total': expense.amount,
              'isDueToday': expense.isDueToday(),
              'nextDue': nextDue,
            };
          }).toList();

          // Sort by next due date
          expenseData.sort((a, b) {
            final dateA = a['nextDue'] as DateTime;
            final dateB = b['nextDue'] as DateTime;
            return dateA.compareTo(dateB);
          });

          // Calculate totals
          final totalShouldHave =
              expenseData.fold<double>(
                0.0,
                (sum, data) => sum + (data['accrued'] as double),
              ) -
              expenseFloor;

          String dur = "Paycheck";
          if (AppSettings.payFrequency == Frequency.daily) {
            paycheck = today.add(Duration(days: 7));
            dur = "Week";
          }
          final dueThisPaycheck = expenseData.fold<double>(0.0, (sum, data) {
            final nextDue = data['nextDue'] as DateTime;
            final expense = data['expense'] as Expense;

            // If expense is due this paycheck.
            if (nextDue.isBefore(paycheck)) {
              return sum + expense.amount;
            }
            return sum;
          });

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
                      Currency.formatInt(totalShouldHave.ceil()),
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXXXL,
                        fontWeight: AppTheme.fontWeightBold,
                        color: AppColorsDark.textPrimary,
                      ),
                    ),
                    SizedBox(height: AppTheme.spacingL),
                    Text(
                      'Due This $dur: ${Currency.format(dueThisPaycheck)}',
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
                child: expenses.isEmpty
                    ? const Center(
                        child: Text(
                          'No expenses yet.\nTap + to add one.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                      )
                    : ListView.builder(
                        itemCount: expenseData.length,
                        itemBuilder: (context, index) {
                          final data = expenseData[index];
                          final expense = data['expense'] as Expense;
                          return ExpenseListItem(
                            name: expense.name,
                            accruedAmount: data['accrued'] as double,
                            totalAmount: data['total'] as double,
                            isDueToday: data['isDueToday'] as bool,
                            nextDue: data['nextDue'] as DateTime,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ExpenseView(expense: expense),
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
