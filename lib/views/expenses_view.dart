import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/account_title.dart';
import 'package:runway/components/dashboard_item.dart';
import 'package:runway/components/expense_list.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/dashboard.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_manager.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';

class ExpensesView extends StatefulWidget {
  final Stream<List<Expense>> Function(int accountId)? watchExpenses;

  const ExpensesView({super.key, this.watchExpenses});

  @override
  State<ExpensesView> createState() => _ExpensesViewState();
}

class _ExpensesViewState extends State<ExpensesView> {
  Category? _category;

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountState>().current;
    final isPremium = context.watch<Premium>().isActiveLazy();
    final expenseStream =
        widget.watchExpenses?.call(account.id) ??
        Database.expenses.watchInAccount(account.id);

    return RunwayScaffold(
      view: RunwayView.expenses,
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
              .where(
                (e) =>
                    !isPremium || _category == null || e.category == _category,
              )
              .toList();
          final snap = expenses.overview(account);

          double burnRate = 0;
          if (!hasNoExpenses) {
            for (ExpenseSnapshot es in snap.expenses) {
              burnRate += es.expense.getBurnRate(DateTimeExt.today());
            }
          }
          final net =
              account.income - burnRate * account.paySchedule.period.days;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppTheme.spacingXXL),
                child: Dashboard(
                  heroLabel: 'Daily Burn Rate',
                  heroContent: Formats.currency(burnRate),
                  heroTip:
                      'Daily Burn Rate is the amount of money you spend per day across all bills.',
                  children: [
                    DashboardItem(
                      label: 'Avg. Paycheck ${net < 0 ? 'Deficit' : 'Margin'}',
                      content: Formats.currency(net < 0 ? -net : net),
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
