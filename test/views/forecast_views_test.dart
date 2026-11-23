import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';
import 'package:runway/views/expenses_view.dart';
import 'package:runway/views/home_view.dart';

RecurringDate _schedule(DateTime origin, Period period) => RecurringDate()
  ..origin = origin
  ..period = period;

Account _account({int id = 42}) => Account()
  ..id = id
  ..name = 'Checking'
  ..paySchedule = _schedule(DateTimeExt.today(), Period.weekly)
  ..income = 500
  ..buffer = 100;

Expense _expense({
  required int id,
  required String name,
  required double amount,
  required DateTime origin,
  required Period period,
  Category category = Category.none,
}) => Expense()
  ..id = id
  ..name = name
  ..amount = amount
  ..schedule = _schedule(origin, period)
  ..category = category;

class _TestPremium extends Premium {
  final bool active;

  _TestPremium({this.active = false});

  @override
  bool isActiveLazy() => active;
}

Future<void> _pumpView(
  WidgetTester tester, {
  required Widget view,
  required Account account,
  required Premium premium,
}) async {
  final accountState = AccountState(account);
  addTearDown(accountState.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AccountState>.value(value: accountState),
        ChangeNotifierProvider<Premium>.value(value: premium),
      ],
      child: MaterialApp(
        theme: AppTheme.buildTheme(Brightness.light),
        home: view,
      ),
    ),
  );
}

void main() {
  group('HomeView', () {
    testWidgets(
      'renders paycheck totals and updates when another paycheck is selected',
      (tester) async {
        final today = DateTimeExt.today();
        final account = _account();
        final controller = StreamController<List<Expense>>.broadcast();
        final premium = _TestPremium();
        final expense = _expense(
          id: 1,
          name: 'Water',
          amount: 60,
          origin: today.tomorrow(),
          period: Period.monthly,
        );

        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await controller.close();
          premium.dispose();
        });

        await _pumpView(
          tester,
          view: HomeView(
            watchExpenses: (accountId) {
              expect(accountId, account.id);
              return controller.stream;
            },
          ),
          account: account,
          premium: premium,
        );
        controller.add([expense]);
        await tester.pump();

        expect(
          find.text('Due This Paycheck: ${Formats.currency(60)}'),
          findsOneWidget,
        );
        expect(find.text('Water'), findsOneWidget);

        await tester.tap(
          find.text(Formats.date(account.paySchedule.findAfter(today))),
        );
        await tester.pump();

        expect(
          find.text('Due This Paycheck: ${Formats.currency(0)}'),
          findsOneWidget,
        );
      },
    );

    testWidgets('filters by category for premium accounts', (tester) async {
      final today = DateTimeExt.today();
      final account = _account();
      final controller = StreamController<List<Expense>>.broadcast();
      final premium = _TestPremium(active: true);
      final bills = [
        _expense(
          id: 1,
          name: 'Water',
          amount: 60,
          origin: today,
          period: Period.monthly,
          category: Category.utilities,
        ),
        _expense(
          id: 2,
          name: 'Rent',
          amount: 800,
          origin: today,
          period: Period.monthly,
          category: Category.housing,
        ),
      ];

      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await controller.close();
        premium.dispose();
      });

      await _pumpView(
        tester,
        view: HomeView(watchExpenses: (_) => controller.stream),
        account: account,
        premium: premium,
      );
      controller.add(bills);
      await tester.pump();
      expect(find.text('Water'), findsOneWidget);
      expect(find.text('Rent'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.bolt));
      await tester.pump();

      expect(find.text('Water'), findsOneWidget);
      expect(find.text('Rent'), findsNothing);
    });
  });

  group('ExpensesView', () {
    testWidgets('shows burn rate and refreshes bills from its stream', (
      tester,
    ) async {
      final today = DateTimeExt.today();
      final account = _account();
      final controller = StreamController<List<Expense>>.broadcast();
      final premium = _TestPremium();
      final expense = _expense(
        id: 1,
        name: 'Internet',
        amount: 70,
        origin: today,
        period: Period.weekly,
      );

      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await controller.close();
        premium.dispose();
      });

      await _pumpView(
        tester,
        view: ExpensesView(
          watchExpenses: (accountId) {
            expect(accountId, account.id);
            return controller.stream;
          },
        ),
        account: account,
        premium: premium,
      );
      controller.add([expense]);
      await tester.pump();

      expect(find.text(Formats.currency(10)), findsOneWidget);
      expect(
        find.text('Avg. Paycheck Margin: ${Formats.currency(430)}'),
        findsOneWidget,
      );
      expect(find.text('Internet'), findsOneWidget);

      controller.add([]);
      await tester.pump();
      expect(find.text('Internet'), findsNothing);
      expect(find.text('Ready for financial clarity?'), findsOneWidget);
    });

    testWidgets('filters by category for premium accounts', (tester) async {
      final today = DateTimeExt.today();
      final account = _account();
      final controller = StreamController<List<Expense>>.broadcast();
      final premium = _TestPremium(active: true);

      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await controller.close();
        premium.dispose();
      });

      await _pumpView(
        tester,
        view: ExpensesView(watchExpenses: (_) => controller.stream),
        account: account,
        premium: premium,
      );
      controller.add([
        _expense(
          id: 1,
          name: 'Water',
          amount: 60,
          origin: today,
          period: Period.monthly,
          category: Category.utilities,
        ),
        _expense(
          id: 2,
          name: 'Rent',
          amount: 800,
          origin: today,
          period: Period.monthly,
          category: Category.housing,
        ),
      ]);
      await tester.pump();
      expect(find.text('Water'), findsOneWidget);
      expect(find.text('Rent'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.bolt));
      await tester.pump();

      expect(find.text('Water'), findsOneWidget);
      expect(find.text('Rent'), findsNothing);
    });
  });
}
