import 'package:flutter/material.dart';
import 'package:runway/components/dashboard.dart';
import 'package:runway/components/expense_list.dart';
import 'package:runway/components/window_pills.dart';
import 'package:runway/extensions/expense_list_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/expenses.dart';
import 'package:runway/models/window.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/paycheck.dart';
import 'package:runway/views/settings_view.dart';
import 'expense_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  Window selectedWindow = Window.current;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Runway'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsView()),
              );
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              final newExpense = Expenses.create();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExpenseView(expense: newExpense),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Expense>>(
        stream: Expenses.watch(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final snap = snapshot.data!.snapshotWindow(
            selectedWindow,
            filterExpenses: selectedWindow != Window.current,
          );

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(
                  AppTheme.spacingXXL,
                ).copyWith(bottom: AppTheme.spacingM),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 82, 115, 255),
                      AppColors.positive,
                    ],
                    begin: AlignmentGeometry.topCenter,
                    end: AlignmentGeometry.bottomCenter,
                    stops: [0.0, 0.7],
                  ),
                ),
                child: Column(
                  children: [
                    Dashboard(
                      snapshot: snap,
                      requiredIncome: snapshot.data!.getRequiredIncome(
                        snap,
                        Paycheck.schedule.findAfter(snap.end),
                      ),
                      duePhrase: selectedWindow.duePhrase,
                    ),
                    SizedBox(height: AppTheme.spacingXXL),
                    WindowPills(
                      initialValue: Window.current,
                      value: selectedWindow,
                      onChanged: (window) => setState(() {
                        selectedWindow = window;
                      }),
                    ),
                  ],
                ),
              ),

              // Expense list
              Expanded(child: ExpenseList(snapshot: snap)),
            ],
          );
        },
      ),
    );
  }
}
