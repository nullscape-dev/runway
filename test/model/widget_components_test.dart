import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/expense_list.dart';
import 'package:runway/components/expense_modal.dart';
import 'package:runway/components/money_form_field.dart';
import 'package:runway/components/paycheck_picker.dart';
import 'package:runway/components/onboarding/account_setup_page.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/color_set_provider.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';
import 'package:runway/views/account_view.dart';
import 'package:runway/views/settings_view.dart';

RecurringDate _schedule(DateTime origin, Period period) => RecurringDate()
  ..origin = origin
  ..period = period;

Account _account({RecurringDate? paySchedule}) => Account()
  ..id = 1
  ..name = 'Checking'
  ..paySchedule = paySchedule ?? _schedule(DateTimeExt.today(), Period.weekly)
  ..income = 1000
  ..buffer = 0;

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.buildTheme(Brightness.light),
  home: Scaffold(body: child),
);

void main() {
  group('PaycheckPicker', () {
    test('builds consecutive weekly paycheck windows from today', () {
      final today = DateTimeExt.today();
      final account = _account(paySchedule: _schedule(today, Period.weekly));

      expect(account.getPaycheckStart(0), today);
      expect(account.getPaycheckStart(1), today.step(Period.weekly, 1));
      expect(account.getPaycheckStart(4), today.step(Period.weekly, 4));
      expect(account.getPaycheckEnd(0), account.getPaycheckStart(1));
      expect(account.getPaycheckEnd(4), account.getPaycheckStart(5));
    });

    test('uses logical occurrence indexes for interval-based paychecks', () {
      final schedule = _schedule(DateTime(2024, 1, 1), Period.weekly)
        ..stride = 2;
      final account = _account(paySchedule: schedule);
      final referenceDate = DateTime(2024, 1, 2);

      expect(
        account.getPaycheckStart(1, referenceDate: referenceDate),
        DateTime(2024, 1, 15),
      );
      expect(
        account.getPaycheckStart(2, referenceDate: referenceDate),
        DateTime(2024, 1, 29),
      );
      expect(
        account.getPaycheckStartFor(DateTime(2024, 1, 8)),
        DateTime(2024, 1, 1),
      );
    });

    test('preserves an anchored month-end date after a clamped payday', () {
      final referenceDate = DateTime(2026, 11, 22);
      final schedule = _schedule(DateTime(2024, 1, 31), Period.monthly);
      final account = _account(paySchedule: schedule);

      expect(
        account.getPaycheckStart(1, referenceDate: referenceDate),
        DateTime(2026, 11, 30),
      );
      expect(
        account.getPaycheckStart(2, referenceDate: referenceDate),
        DateTime(2026, 12, 31),
      );
    });

    test('maps dates to the paycheck window starting on or before them', () {
      final account = _account(
        paySchedule: _schedule(DateTime(2024, 1, 5), Period.weekly),
      );

      expect(
        account.getPaycheckStartFor(DateTime(2024, 1, 4)),
        DateTime(2023, 12, 29),
      );
      expect(
        account.getPaycheckStartFor(DateTime(2024, 1, 5)),
        DateTime(2024, 1, 5),
      );
      expect(
        account.getPaycheckStartFor(DateTime(2024, 1, 11)),
        DateTime(2024, 1, 5),
      );
      expect(
        account.getPaycheckStartFor(DateTime(2024, 1, 12)),
        DateTime(2024, 1, 12),
      );
    });

    testWidgets(
      'keeps each line centered and equally spaced from both markers',
      (tester) async {
        await tester.pumpWidget(
          _app(
            Center(
              child: SizedBox(
                width: 360,
                child: PaycheckPicker(
                  account: _account(),
                  selected: 2,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );

        final parts = find.descendant(
          of: find.byType(PaycheckPicker),
          matching: find.byType(Container),
        );
        final rects = tester
            .renderObjectList<RenderBox>(parts)
            .map((box) => box.localToGlobal(Offset.zero) & box.size);
        final markers = rects
            .where((rect) => rect.width == rect.height)
            .toList();
        final lines = rects.where((rect) => rect.width > rect.height).toList();
        expect(markers, hasLength(PaycheckPicker.paycheckCount));
        expect(lines, hasLength(markers.length - 1));
        const gap = 6.0;
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          expect(line.width, closeTo(lines.first.width, 0.01));
          expect(line.left - markers[i].right, closeTo(gap, 0.01));
          expect(markers[i + 1].left - line.right, closeTo(gap, 0.01));
          expect(line.center.dy, markers[i].center.dy);
          expect(line.center.dy, markers[i + 1].center.dy);
        }
      },
    );

    testWidgets('shows the today marker and reports a changed selection', (
      tester,
    ) async {
      final account = _account();
      int? selected;
      final targetDate = account.getPaycheckStart(2);

      await tester.pumpWidget(
        _app(
          Center(
            child: PaycheckPicker(
              account: account,
              selected: 0,
              onChanged: (value) => selected = value,
            ),
          ),
        ),
      );

      expect(find.text('Today'), findsOneWidget);
      await tester.tap(find.text(Formats.date(targetDate)));
      await tester.pump();
      expect(selected, 2);
    });
  });

  testWidgets('MoneyFormField formats typed digits as cents', (tester) async {
    final controller = TextEditingController();

    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.all(24),
          child: MoneyFormField(label: 'Amount', controller: controller),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '12345');
    await tester.pump();
    expect(controller.text, '123.45');

    await tester.enterText(find.byType(TextFormField), '0');
    await tester.pump();
    expect(controller.text, '0.00');
    controller.dispose();
  });

  testWidgets('ScheduleInput exposes one field for period and interval', (
    tester,
  ) async {
    final schedule = _schedule(DateTime(2024, 1, 31), Period.weekly);
    Period? changedPeriod;
    int? changedInterval;

    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.all(24),
          child: ScheduleInput(
            value: schedule,
            onChanged: (value) {
              changedPeriod = value.period;
              changedInterval = value.interval;
            },
          ),
        ),
      ),
    );

    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Interval'), findsNothing);
    expect(find.text('Period'), findsNothing);
    final scheduleDecoration = tester
        .widgetList<InputDecorator>(find.byType(InputDecorator))
        .firstWhere(
          (decoration) => decoration.decoration.labelText == 'Schedule',
        );
    expect(scheduleDecoration.decoration.isDense, isTrue);
    expect(
      scheduleDecoration.decoration.contentPadding,
      const EdgeInsets.only(bottom: AppTheme.spacingS),
    );
    expect(
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .isDense,
      isTrue,
    );
    expect(
      tester
          .widget<DropdownButton<Period>>(find.byType(DropdownButton<Period>))
          .isDense,
      isTrue,
    );

    await tester.tap(find.byType(DropdownButton<Period>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month').last);
    await tester.pumpAndSettle();

    expect(changedPeriod, Period.monthly);
    expect(schedule.period, Period.monthly);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every other').last);
    await tester.pumpAndSettle();

    expect(changedInterval, 2);
    expect(schedule.interval, 2);
  });

  testWidgets('ScheduleInput displays imported intervals above its presets', (
    tester,
  ) async {
    final schedule = _schedule(DateTime(2024, 1, 31), Period.weekly)
      ..stride = 10;

    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.all(24),
          child: ScheduleInput(value: schedule, onChanged: (_) {}),
        ),
      ),
    );

    expect(find.text('Every 10'), findsOneWidget);
  });

  testWidgets('ScheduleInput pluralizes period labels from interval 3', (
    tester,
  ) async {
    final schedule = _schedule(DateTime(2024, 1, 31), Period.weekly);

    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(24),
            child: ScheduleInput(
              value: schedule,
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Week'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every 3').last);
    await tester.pumpAndSettle();

    expect(schedule.interval, 3);
    expect(find.text('Weeks'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every other').last);
    await tester.pumpAndSettle();

    expect(schedule.interval, 2);
    expect(find.text('Week'), findsOneWidget);
  });

  testWidgets('AccountSetupPage submits its paycheck schedule and income', (
    tester,
  ) async {
    RecurringDate? submittedSchedule;
    double? submittedIncome;

    await tester.pumpWidget(
      _app(
        AccountSetupPage(
          onContinue: (schedule, income) {
            submittedSchedule = schedule;
            submittedIncome = income;
          },
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButton<Period>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tester.tap(find.text('Get Started'));
    await tester.pump();

    expect(submittedSchedule!.period, Period.monthly);
    expect(submittedIncome, 1234.56);
  });

  testWidgets('ExpenseList renders empty state and routes bill taps', (
    tester,
  ) async {
    final today = DateTimeExt.today();
    var tapped = false;
    var categoryTapped = false;
    final expense = Expense()
      ..name = 'Water'
      ..amount = 75
      ..category = Category.utilities
      ..schedule = _schedule(today.tomorrow(), Period.monthly);
    final snapshot = OverviewSnapshot(
      account: _account(),
      expenses: [ExpenseSnapshot(expense: expense, nextDue: today.tomorrow())],
    );

    await tester.pumpWidget(
      _app(
        ExpenseList(
          snapshot: snapshot,
          onExpenseTap: (_) => tapped = true,
          onExpenseIconTap: (_) => categoryTapped = true,
          onExpenseDismiss: (_) {},
          emptyText: 'No bills here',
          showAddButton: false,
        ),
      ),
    );

    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bolt));
    expect(categoryTapped, isTrue);
    await tester.tap(find.text('Water'));
    expect(tapped, isTrue);
  });

  testWidgets('ExpenseModal exposes core bill fields and pay mode', (
    tester,
  ) async {
    final expense = Expense()
      ..name = 'Rent'
      ..amount = 1250
      ..schedule = _schedule(DateTimeExt.today(), Period.monthly);

    await tester.pumpWidget(
      _app(
        ExpenseModal(
          expense: expense,
          onDelete: () async {},
          onClear: () async {},
          onUnclear: () async {},
        ),
      ),
    );

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Amount'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Pay Mode'), findsOneWidget);
    expect(find.text('Saves on close'), findsOneWidget);
  });

  testWidgets('AccountView renders account settings', (tester) async {
    final accountState = AccountState(_account());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AccountState>.value(value: accountState),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(Brightness.light),
          home: AccountView(account: _account(), countAccounts: () async => 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.text('PAYCHECK'), findsOneWidget);
    expect(find.text('TARGET BALANCE'), findsOneWidget);
    expect(find.text('Account Name'), findsOneWidget);
    expect(find.text('Expected Income'), findsOneWidget);
    expect(find.text('Minimum Balance'), findsOneWidget);
    expect(find.text('Checking'), findsNWidgets(2));
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Delete Account'),
          )
          .onPressed,
      isNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    accountState.dispose();
  });

  testWidgets('SettingsView keeps data settings and omits account fields', (
    tester,
  ) async {
    final accountState = AccountState(_account());
    final colorSetProvider = ColorSetProvider(0);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AccountState>.value(value: accountState),
          ChangeNotifierProvider<ColorSetProvider>.value(
            value: colorSetProvider,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(Brightness.light),
          home: const SettingsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PAYCHECK'), findsNothing);
    expect(find.text('TARGET BALANCE'), findsNothing);
    expect(find.text('COLORS'), findsOneWidget);
    expect(find.text('DATA'), findsOneWidget);
    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Import'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    accountState.dispose();
    colorSetProvider.dispose();
  });
}
