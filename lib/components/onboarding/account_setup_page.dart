import 'package:material_ui/material_ui.dart';
import 'package:runway/components/money_form_field.dart';
import 'package:runway/components/onboarding/onboarding_page.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class AccountSetupPage extends StatefulWidget {
  final void Function(RecurringDate schedule, double income) onContinue;

  const AccountSetupPage({super.key, required this.onContinue});

  @override
  State<AccountSetupPage> createState() => _AccountSetupPageState();
}

class _AccountSetupPageState extends State<AccountSetupPage> {
  late RecurringDate _schedule;
  late TextEditingController _incomeController;

  @override
  void initState() {
    super.initState();
    _schedule = RecurringDate()
      ..origin = DateTimeExt.today()
      ..period = Period.weekly;
    _incomeController = TextEditingController(text: '0.00');
  }

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      onContinue: () => widget.onContinue(
        _schedule,
        double.tryParse(_incomeController.text) ?? 0,
      ),
      continueText: 'Get Started',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Setup your\nPaycheck',
            style: TextStyle(
              color: context.accents.onPositive,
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
          SizedBox(height: AppTheme.spacingM),
          MoneyFormField(
            controller: _incomeController,
            label: 'Estimated Income',
          ),
          SizedBox(height: AppTheme.spacingXXXL),
        ],
      ),
    );
  }
}
