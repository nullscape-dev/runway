import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';
import 'package:runway/views/account_view.dart';

class AccountSelectionView extends StatelessWidget {
  final Stream<List<Account>> Function()? watchAccounts;
  final Stream<List<Expense>> Function(int accountId)? watchExpenses;

  const AccountSelectionView({
    super.key,
    this.watchAccounts,
    this.watchExpenses,
  });

  @override
  Widget build(BuildContext context) {
    final isPremium = context.watch<Premium>().isActiveLazy();
    return RunwayScaffold(
      view: RunwayView.accounts,
      navigationButton: NavigationButton.back,
      title: 'Accounts',
      gradient: context.accents.gradient,
      actions: [
        if (isPremium)
          _addAccountButton(context)
        else
          StreamBuilder<List<Account>>(
            stream: watchAccounts?.call() ?? Database.accounts.watch(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isNotEmpty) {
                return const SizedBox.shrink();
              }
              return _addAccountButton(context);
            },
          ),
      ],
      body: StreamBuilder<List<Account>>(
        stream: watchAccounts?.call() ?? Database.accounts.watch(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(
                color: context.accents.onPositive,
              ),
            );
          }

          final accounts = snapshot.data ?? const <Account>[];
          if (accounts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingXL),
                child: Text(
                  'Create an account to get started.',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeL,
                    color: context.accents.onPositive,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final currentId = context.watch<AccountState>().current.id;
          return ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingM,
              vertical: AppTheme.spacingL,
            ),
            itemCount: accounts.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTheme.spacingM),
            itemBuilder: (context, index) {
              final account = accounts[index];
              final isCurrent = account.id == currentId;
              return StreamBuilder<List<Expense>>(
                stream:
                    watchExpenses?.call(account.id) ??
                    Database.expenses.watchInAccount(account.id),
                builder: (context, expenseSnapshot) {
                  final expenses = expenseSnapshot.data ?? const <Expense>[];
                  final paycheck = expenses.snapshotPaycheck(account, 0);
                  final requiredIncome = expenses.getRequiredIncome(
                    paycheck,
                    account.paySchedule.findAfter(paycheck.end),
                  );
                  var income = paycheck.account.income - requiredIncome;
                  var incomeLabel = 'Estimated Margin';
                  if (income <= 0) {
                    income *= -1;
                    incomeLabel = 'Target Income';
                  }
                  return _AccountCard(
                    account: account,
                    isCurrent: isCurrent,
                    targetBalance: paycheck.requiredBalance,
                    dueThisPaycheck: paycheck.totalDue + paycheck.totalOverdue,
                    incomeLabel: incomeLabel,
                    income: income,
                    onSelect: () => _selectAccount(context, account),
                    onEdit: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => AccountView(account: account),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _addAccountButton(BuildContext context) {
    return FloatingIconButton(
      icon: Icons.add,
      onPressed: () {
        final account = Database.accounts.create()..name = 'New Account';
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => AccountView(account: account, isNewAccount: true),
          ),
        );
      },
    );
  }

  Future<void> _selectAccount(BuildContext context, Account account) async {
    context.read<AccountState>().swap(account);
    AppSettings.defaultAccountId = account.id;
    await AppSettings.save();
    if (context.mounted) Navigator.pop(context);
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;
  final bool isCurrent;
  final double targetBalance;
  final double dueThisPaycheck;
  final String incomeLabel;
  final double income;
  final VoidCallback onSelect;
  final VoidCallback onEdit;

  const _AccountCard({
    required this.account,
    required this.isCurrent,
    required this.targetBalance,
    required this.dueThisPaycheck,
    required this.incomeLabel,
    required this.income,
    required this.onSelect,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: context.colors.surface,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSelect,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeL,
                              fontWeight: AppTheme.fontWeightBold,
                            ),
                          ),
                        ),
                        if (isCurrent)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: AppTheme.spacingXS,
                            ),
                            child: Icon(
                              Icons.check_circle,
                              color: context.accents.positive,
                              size: AppTheme.fontSizeL,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    _metric(
                      context,
                      'Target Balance',
                      Formats.currencyInt(targetBalance.ceil()),
                    ),
                    _metric(
                      context,
                      'Due This Paycheck',
                      Formats.currency(dueThisPaycheck),
                    ),
                    _metric(
                      context,
                      incomeLabel,
                      Formats.currency(income),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spacingXS),
            child: IconButton(
              tooltip: 'Edit account',
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined, color: context.colors.secondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spacingXXS),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeM,
                color: context.colors.secondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: AppTheme.fontSizeM,
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
