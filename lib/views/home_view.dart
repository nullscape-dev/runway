import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/dashboard_item.dart';
import 'package:runway/components/expense_list.dart';
import 'package:runway/components/expense_modal.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/dashboard.dart';
import 'package:runway/components/paycheck_picker.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedPaycheck = 0;
  Category? _category;

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountState>().current;
    final isPremium = context.watch<Premium>().isActiveLazy();

    return RunwayScaffold(
      view: RunwayView.home,
      gradient: AppColors.defaultGradient,
      actions: [
        FloatingIconButton(
          icon: Icons.add,
          onPressed: () {
            _showExpenseModal(Database.expenses.create(context));
          },
        ),
      ],
      body: StreamBuilder<List<Expense>>(
        stream: Database.expenses.watchInAccount(account.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final hasNoExpenses = snapshot.data!.isEmpty;
          final expenses = snapshot.data!
              .where(
                (e) =>
                    !isPremium || _category == null || e.category == _category,
              )
              .toList();
          final snap = expenses.snapshotPaycheck(account, _selectedPaycheck);

          final requiredIncome = expenses.getRequiredIncome(
            snap,
            account.paySchedule.findAfter(snap.end),
          );
          var income = snap.account.income - requiredIncome;
          var incomePhrase = 'Estimated Margin';
          var incomeTip =
              'Estimated Margin is the extra money you\'ll have on your next paycheck.';
          if (income <= 0) {
            income *= -1;
            incomePhrase = 'Target Income';
            incomeTip =
                'Target Income is the money you\'ll need on your next paycheck to stay on track with Target Balance.';
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(
                  AppTheme.spacingXXL,
                ).copyWith(bottom: AppTheme.spacingM),
                child: Column(
                  children: [
                    Dashboard(
                      heroLabel: 'Target Balance',
                      heroContent: Formats.currencyInt(
                        snap.requiredBalance.ceil(),
                      ),
                      heroTip:
                          'Target Balance is how much you need today to pay this and future cycle\'s bills on time. Includes a small safety buffer.',
                      children: [
                        DashboardItem(
                          label: 'Due This Paycheck',
                          content: Formats.currency(
                            snap.totalDue + snap.totalOverdue,
                          ),
                        ),
                        DashboardItem(
                          label: incomePhrase,
                          content: Formats.currency(income),
                          tip: incomeTip,
                        ),
                      ],
                    ),
                    SizedBox(height: AppTheme.spacingXXXL),
                    PaycheckPicker(
                      account: account,
                      selected: _selectedPaycheck,
                      onChanged: (value) {
                        setState(() => _selectedPaycheck = value);
                      },
                    ),
                  ],
                ),
              ),

              // Expense list
              Expanded(
                child: ExpenseList(
                  snapshot: snap,
                  onExpenseTap: (expense) {
                    _showExpenseModal(expense);
                  },
                  onExpenseIconTap: (expense) {
                    setState(
                      () => _category = _category == null
                          ? expense.category
                          : null,
                    );
                  },
                  onExpenseDismiss: _deleteExpense,
                  emptyText: hasNoExpenses
                      ? 'Ready for financial clarity?'
                      : 'Nothing is due this paycheck!',
                  showAddButton: hasNoExpenses,
                  isPremium: isPremium,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showExpenseModal(Expense expense) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ExpenseModal(
        expense: expense,
        onDelete: () => _deleteExpense(expense),
        onClear: () => _clearExpense(expense),
        onUnclear: () => _unclearExpense(expense),
      ),
    );
  }

  Future<void> _deleteExpense(Expense expense) async {
    await Database.expenses.delete(expense.id);
  }

  Future<void> _clearExpense(Expense expense) async {
    if (expense.isOverdue) {
      await Database.expenses.delete(expense.id);
    } else {
      expense.clear();
      await Database.expenses.save(expense);
    }
  }

  Future<void> _unclearExpense(Expense expense) async {
    expense.unclear();
    Expense? overdue = expense.tryCreateOverdueExpense();
    if (overdue != null) {
      await Database.expenses.save(overdue);
      expense.clear();
    }

    await Database.expenses.save(expense);
  }
}
