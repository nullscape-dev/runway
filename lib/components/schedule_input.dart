import 'package:flutter/material.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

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
        prefixIcon: Icon(
          Icons.schedule,
          color: AppColors.of(context).textSecondary,
        ),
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
            data: MediaQuery.of(context).platformBrightness == Brightness.light
                ? AppTheme.lightTheme
                : AppTheme.darkTheme,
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
            text:
                '${value.origin.month}/${value.origin.day}/${value.origin.year}',
          ),
          readOnly: true, // Prevents manual editing
          decoration: AppTheme.buildInputDecoration(
            context,
            labelText: 'Start Date',
            prefixIcon: Icon(
              Icons.calendar_today,
              color: AppColors.of(context).secondary,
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
