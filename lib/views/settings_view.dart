import 'package:flutter/material.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/models/settings.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late RecurringDate _paySchedule;

  @override
  void initState() {
    super.initState();
    _paySchedule = AppSettings.paySchedule;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) return;

        AppSettings.paySchedule = _paySchedule;
        await AppSettings.save();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: Padding(
          padding: EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PAYCHECK',
                style: TextStyle(
                  fontSize: AppTheme.fontSizeS,
                  fontWeight: AppTheme.fontWeightMedium,
                  letterSpacing: 1.5,
                  color: colors.tertiary,
                ),
              ),
              SizedBox(height: AppTheme.spacingM),
              ScheduleInput(
                value: _paySchedule,
                onChanged: (value) => setState(() {
                  _paySchedule = value;
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
