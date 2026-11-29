import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/views/account_selection_view.dart';

Account _account(int id, String name) => Account()
  ..id = id
  ..name = name
  ..paySchedule = (RecurringDate()
    ..origin = DateTime.now()
    ..period = Period.monthly);

class _TestPremium extends Premium {
  final bool active;

  _TestPremium(this.active);

  @override
  bool isActiveLazy() => active;
}

Future<void> _pumpAccountSelection(
  WidgetTester tester, {
  required List<Account> accounts,
  required bool isPremium,
}) async {
  final state = AccountState(
    accounts.isEmpty ? _account(-1, 'Current') : accounts.first,
  );
  final premium = _TestPremium(isPremium);
  addTearDown(state.dispose);
  addTearDown(premium.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AccountState>.value(value: state),
        ChangeNotifierProvider<Premium>.value(value: premium),
      ],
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
  testWidgets('free users can add an account when they have none', (
    tester,
  ) async {
    await _pumpAccountSelection(tester, accounts: [], isPremium: false);

    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('free users cannot add a second account', (tester) async {
    await _pumpAccountSelection(
      tester,
      accounts: [_account(1, 'Checking')],
      isPremium: false,
    );

    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('free users cannot add an account after the first', (
    tester,
  ) async {
    await _pumpAccountSelection(
      tester,
      accounts: [_account(1, 'Checking'), _account(2, 'Dashing')],
      isPremium: false,
    );

    expect(find.text('Checking'), findsOneWidget);
    expect(find.text('Dashing'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('premium users can add accounts beyond the free limit', (
    tester,
  ) async {
    await _pumpAccountSelection(
      tester,
      accounts: [_account(1, 'Checking'), _account(2, 'Dashing')],
      isPremium: true,
    );

    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
