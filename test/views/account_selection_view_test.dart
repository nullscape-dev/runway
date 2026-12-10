import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/views/account_selection_view.dart';

Account _account(int id, String name) => Account()
  ..id = id
  ..name = name
  ..paySchedule = (RecurringDate()
    ..origin = DateTime.now()
    ..period = Period.monthly);

Future<void> _pumpAccountSelection(
  WidgetTester tester, {
  required List<Account> accounts,
}) async {
  final state = AccountState(
    accounts.isEmpty ? _account(-1, 'Current') : accounts.first,
  );
  addTearDown(state.dispose);

  await tester.pumpWidget(
    ChangeNotifierProvider<AccountState>.value(
      value: state,
      child: MaterialApp(
        theme: AppTheme.buildTheme(Brightness.light),
        home: AccountSelectionView(
          watchAccounts: () => Stream.value(accounts),
          watchExpenses: (_) => Stream.value(const <Expense>[]),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('can add an account when there are none', (tester) async {
    await _pumpAccountSelection(tester, accounts: []);

    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('can add accounts when one already exists', (tester) async {
    await _pumpAccountSelection(tester, accounts: [_account(1, 'Checking')]);

    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('can add accounts when multiple already exist', (tester) async {
    await _pumpAccountSelection(
      tester,
      accounts: [_account(1, 'Checking'), _account(2, 'Dashing')],
    );

    expect(find.text('Checking'), findsOneWidget);
    expect(find.text('Dashing'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
