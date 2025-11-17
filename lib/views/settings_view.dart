import 'package:flutter/material.dart';
import 'package:runway/models/settings.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/date_util.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late Frequency _payFrequency;
  late DateTime _payStartDate;

  @override
  void initState() {
    super.initState();
    _payFrequency = AppSettings.payFrequency;
    _payStartDate = AppSettings.payStartDate;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) return;

        AppSettings.payFrequency = _payFrequency;
        AppSettings.payStartDate = _payStartDate;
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

              // Paycheck Frequency
              DropdownButtonFormField<Frequency>(
                initialValue: _payFrequency,
                decoration: InputDecoration(
                  labelText: 'Frequency',
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
                items: Frequency.values
                    .map(
                      (freq) => DropdownMenuItem(
                        value: freq,
                        child: Text(
                          freq.name[0].toUpperCase() + freq.name.substring(1),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _payFrequency = value;
                    });
                  }
                },
              ),

              SizedBox(height: AppTheme.spacingM),

              // Next Paycheck Date
              ListTile(
                title: const Text('Date'),
                subtitle: Text(
                  '${_payStartDate.month}/${_payStartDate.day}/${_payStartDate.year}',
                ),
                trailing: const Icon(Icons.calendar_today),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: BorderSide(color: colors.textPrimary),
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _payStartDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    setState(() {
                      _payStartDate = picked;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
