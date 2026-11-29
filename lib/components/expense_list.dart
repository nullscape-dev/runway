import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/expense_list_item.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class ExpenseList extends StatelessWidget {
  final ISnapshot snapshot;
  final void Function(Expense expense) onExpenseTap;
  final void Function(Expense expense) onExpenseIconTap;
  final void Function(Expense expense) onExpenseDismiss;

  final String emptyText;
  final bool showAddButton;
  final bool isPremium;

  const ExpenseList({
    super.key,
    required this.snapshot,
    required this.onExpenseTap,
    required this.onExpenseIconTap,
    required this.onExpenseDismiss,
    required this.emptyText,
    required this.showAddButton,
    required this.isPremium,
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
              onPressed: () => onExpenseTap(
                Database.expenses.create(context.read<AccountState>().current),
              ),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all<Color>(
                  context.accents.positive,
                ),
              ),
              child: Text(
                'Add a Bill',
                style: TextStyle(color: context.accents.onPositive),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return SafeArea(
      child: ListView.builder(
        itemCount: snapshot.expenses.length,
        itemBuilder: (context, index) {
          final es = snapshot.expenses[index];
          return ExpenseListItem(
            key: Key(es.expense.id.toString()),
            es: es,
            isFirst: index == 0,
            isPremium: isPremium,
            onTap: () => onExpenseTap(es.expense),
            onIconTap: () => onExpenseIconTap(es.expense),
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
