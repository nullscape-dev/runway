import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/account_title.dart';
import 'package:runway/components/dashboard_item.dart';
import 'package:runway/components/expense_list.dart';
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
import 'package:runway/models/expense_manager.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';

class HomeView extends StatefulWidget {
  final Stream<List<Expense>> Function(int accountId)? watchExpenses;

  const HomeView({super.key, this.watchExpenses});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedPaycheck = 0;
  Category? _category;

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountState>().current;
    final expenseStream =
        widget.watchExpenses?.call(account.id) ??
        Database.expenses.watchInAccount(account.id);

    return RunwayScaffold(
      view: RunwayView.home,
      gradient: context.accents.gradient,
      titleWidget: AccountTitle(
        name: account.name,
        onTap: () => Navigator.pushNamed(context, '/accounts'),
      ),
      actions: [
        FloatingIconButton(
          icon: Icons.add,
          onPressed: () {
            ExpenseManager.createAndEdit(context);
          },
        ),
      ],
      body: StreamBuilder<List<Expense>>(
        stream: expenseStream,
        builder: (context, snapshot) {
          final data = snapshot.data ?? const [];
          final hasNoExpenses = data.isEmpty;
          final expenses = data
              .where((e) => _category == null || e.category == _category)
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
            incomeTip = 'Target Income is the money you\'ll need on your next paycheck to stay on track with Target Balance.';
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(
                  top: AppTheme.spacingXXL,
                  bottom: AppTheme.spacingM,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingXXL,
                      ),
                      child: Dashboard(
                        heroLabel: 'Target Balance',
                        heroContent: Formats.currencyInt(
                          snap.requiredBalance.ceil(),
                        ),
                        heroTip: 'Target Balance is how much you need today to pay this and future cycle\'s bills on time. Includes a small safety buffer.',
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
                    ),
                    SizedBox(height: AppTheme.spacingXXXL),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingXL,
                      ),
                      child: PaycheckPicker(
                        account: account,
                        selected: _selectedPaycheck,
                        onChanged: (value) {
                          setState(() => _selectedPaycheck = value);
                        },
                      ),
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
                  onExpenseDismiss: (expense) {
                    Database.expenses.delete(expense.id);
                  },
                  emptyText: hasNoExpenses
                      ? 'Ready for financial clarity?'
                      : 'Nothing is due this paycheck!',
                  showAddButton: hasNoExpenses,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
