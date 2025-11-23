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
      initialValue: value.frequency,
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
          this.value.frequency = value;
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
          builder: (context, child) {
            // Apply your app's theme to the date picker for consistency
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.dark(
                  primary: AppColors.of(
                    context,
                  ).primary, // Your app's primary color
                  onPrimary: Colors.white,
                  onSurface: AppColors.of(context).secondary, // Text color
                  surface: AppColors.of(
                    context,
                  ).background, // Background of the picker itself
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.of(
                      context,
                    ).primary, // Buttons in picker
                  ),
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          value.origin = picked;
          onChanged(value);
        }
      },
      child: AbsorbPointer(
        // Prevents keyboard from appearing
        child: TextField(
          controller: TextEditingController(
            // Use intl package for clean date formatting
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
