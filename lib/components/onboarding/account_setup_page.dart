import 'package:flutter/material.dart';
import 'package:runway/components/onboarding/onboarding_page.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class AccountSetupPage extends StatefulWidget {
  final void Function(RecurringDate schedule) onContinue;

  const AccountSetupPage({super.key, required this.onContinue});

  @override
  State<AccountSetupPage> createState() => _AccountSetupPageState();
}

class _AccountSetupPageState extends State<AccountSetupPage> {
  late RecurringDate _schedule;

  @override
  void initState() {
    _schedule = RecurringDate()
      ..origin = DateTimeExt.today()
      ..period = Period.weekly;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      onContinue: () => widget.onContinue(_schedule),
      continueText: 'Get Started',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Setup your\nPay Cycle',
            style: TextStyle(
              color: AppColorsDark.textPrimary,
              fontSize: AppTheme.fontSizeXXXL,
              fontWeight: AppTheme.fontWeightBold,
              height: 1.15,
            ),
          ),
          SizedBox(height: AppTheme.spacingXXXL),
          ScheduleInput(
            value: _schedule,
            onChanged: (value) => setState(() => _schedule = value),
          ),
          SizedBox(height: AppTheme.spacingXXXL),
        ],
      ),
    );
  }
}
