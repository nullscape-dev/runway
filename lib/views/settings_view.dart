import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/privacy_and_terms.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/components/schedule_input.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  Widget build(BuildContext context) {
    final state = context.read<AccountState>();
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) return;
        await state.save();
      },
      child: RunwayScaffold(
        view: RunwayView.settings,
        navigationButton: NavigationButton.back,
        title: 'Settings',
        background: AppColors.positive,
        body: Padding(
          padding: const EdgeInsets.only(top: AppTheme.spacingS),
          child: ContentSheet(
            child: Padding(
              padding: EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PAYCHECK',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeM,
                      fontWeight: AppTheme.fontWeightMedium,
                      letterSpacing: 1.5,
                      color: AppColors.positive,
                    ),
                  ),
                  SizedBox(height: AppTheme.spacingM),
                  ScheduleInput(
                    value: state.current.paySchedule,
                    onChanged: (value) => setState(() {
                      state.current.paySchedule = value;
                    }),
                  ),
                  SizedBox(height: AppTheme.spacingXL),
                  Text(
                    'TARGET BALANCE',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeM,
                      fontWeight: AppTheme.fontWeightMedium,
                      letterSpacing: 1.5,
                      color: AppColors.positive,
                    ),
                  ),
                  SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    initialValue: state.current.buffer.toStringAsFixed(2),
                    onChanged: (value) {
                      state.current.buffer = double.tryParse(value) ?? 0.0;
                    },
                    decoration: AppTheme.buildInputDecoration(
                      context,
                      labelText: 'Safety Buffer',
                      prefixIcon: Icon(
                        Icons.attach_money,
                        color: AppColors.of(context).textSecondary,
                      ),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) {
                      final amount = double.tryParse(value ?? '0');
                      if ((amount == null || amount <= 0)) {
                        return 'Enter a valid amount.';
                      }
                      return null;
                    },
                  ),
                  Spacer(),
                  PrivacyAndTerms(color: AppColors.of(context).textPrimary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
