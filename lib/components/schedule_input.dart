import 'package:flutter/material.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';

class ScheduleInput extends StatelessWidget {
  final RecurringDate value;
  final ValueChanged<RecurringDate> onChanged;

  const ScheduleInput({
    super.key,
    required this.value,
    required this.onChanged,
  });

  Widget _buildPeriodInput(BuildContext context) {
    return DropdownButtonFormField<Period>(
      initialValue: value.period,
      decoration: AppTheme.buildInputDecoration(
        context,
        labelText: 'Period',
        prefixIcon: Icon(Icons.schedule, color: context.colors.secondary),
      ),
      items: Period.values
          .map(
            (freq) => DropdownMenuItem(
              value: freq,
              child: Text(freq.name[0].toUpperCase() + freq.name.substring(1)),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          this.value.period = value;
          onChanged(this.value);
        }
      },
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value.origin,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) => Theme(
            data: AppTheme.buildTheme(
              MediaQuery.of(context).platformBrightness,
            ),
            child: child!,
          ),
        );
        if (picked != null) {
          value.origin = picked;
          onChanged(value);
        }
      },
      child: AbsorbPointer(
        // Prevents keyboard from appearing
        child: TextFormField(
          controller: TextEditingController(
            text: Formats.date(value.origin, year: true),
          ),
          readOnly: true, // Prevents manual editing
          decoration: AppTheme.buildInputDecoration(
            context,
            labelText: 'Date',
            prefixIcon: Icon(
              Icons.calendar_today,
              color: context.colors.secondary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPeriodInput(context),
        const SizedBox(height: AppTheme.spacingM),
        _buildDatePicker(context),
      ],
    );
  }
}
