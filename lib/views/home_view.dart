import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/dashboard.dart';
import 'package:runway/components/expense_list.dart';
import 'package:runway/components/expense_modal.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/paycheck_picker.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/models/window.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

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
          final snap = expenses.snapshotPaycheck(
            account,
            _selectedPaycheck,
            filterExpenses: true,
          );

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
                      snapshot: snap,
                      requiredIncome: expenses.getRequiredIncome(
                        snap,
                        account.paySchedule.findAfter(snap.end),
                      ),
                      duePhrase: Window.current.duePhrase,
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
                      : 'Nothing is due ${Window.current.duePhrase.toLowerCase()}!',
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
