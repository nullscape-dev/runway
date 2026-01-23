import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/dashboard.dart';
import 'package:runway/components/expense_list.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_manager.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class ExpensesView extends StatefulWidget {
  const ExpensesView({super.key});

  @override
  State<ExpensesView> createState() => _ExpensesViewState();
}

class _ExpensesViewState extends State<ExpensesView> {
  Category? _category;

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountState>().current;
    final isPremium = context.watch<Premium>().isActiveLazy();

    return RunwayScaffold(
      view: RunwayView.expenses,
      gradient: AppColors.defaultGradient,
      actions: [
        FloatingIconButton(
          icon: Icons.add,
          onPressed: () {
            ExpenseManager.createAndEdit(context);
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
          final snap = expenses.overview(account);

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppTheme.spacingXXL),
                child: Column(
                  children: [
                    Dashboard(
                      snapshot: snap,
                      requiredIncome: 0,
                      duePhrase: 'This Paycheck',
                    ),
                  ],
                ),
              ),

              // Expense list
              Expanded(
                child: ExpenseList(
                  snapshot: snap,
                  onExpenseTap: (expense) {
                    ExpenseManager.edit(context, expense);
                  },
                  onExpenseIconTap: (expense) {
                    setState(
                      () => _category = _category == null
                          ? expense.category
                          : null,
                    );
                  },
                  onExpenseDismiss: ExpenseManager.delete,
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
}
