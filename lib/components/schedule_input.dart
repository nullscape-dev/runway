import 'package:material_ui/material_ui.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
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
    return DropdownButton<Period>(
      value: value.period,
      isDense: true,
      isExpanded: true,
      items: Period.values.map((period) {
        final singularLabel = switch (period) {
          Period.daily => 'Day',
          Period.weekly => 'Week',
          Period.biweekly => 'Biweek',
          Period.monthly => 'Month',
          Period.yearly => 'Year',
        };
        final label = value.interval >= 3 ? '${singularLabel}s' : singularLabel;
        return DropdownMenuItem(value: period, child: Text(label));
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          this.value.period = value;
          onChanged(this.value);
        }
      },
    );
  }

  Widget _buildIntervalInput(BuildContext context) {
    final intervalOptions = <int>{
      ...List.generate(6, (index) => index + 1),
      value.interval,
    }.toList()..sort();

    return DropdownButton<int>(
      value: value.interval,
      isDense: true,
      isExpanded: true,
      items: intervalOptions.map((interval) {
        final label = interval == 1
            ? 'Every'
            : interval == 2
            ? 'Every other'
            : 'Every $interval';
        return DropdownMenuItem(value: interval, child: Text(label));
      }).toList(),
      onChanged: (interval) {
        if (interval != null) {
          value.stride = interval;
          onChanged(value);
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
        InputDecorator(
          decoration:
              AppTheme.buildInputDecoration(
                context,
                labelText: 'Schedule',
                prefixIcon: Icon(
                  Icons.schedule,
                  color: context.colors.secondary,
                  size: AppTheme.fontSizeXL,
                ),
              ).copyWith(
                isDense: true,
                contentPadding: const EdgeInsets.only(
                  bottom: AppTheme.spacingS,
                ),
              ),
          child: DropdownButtonHideUnderline(
            child: Row(
              children: [
                Expanded(child: _buildIntervalInput(context)),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(child: _buildPeriodInput(context)),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        _buildDatePicker(context),
      ],
    );
  }
}
