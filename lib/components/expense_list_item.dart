import 'package:flutter/material.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/currency.dart';
import 'package:runway/utils/date_util.dart';

class ExpenseListItem extends StatelessWidget {
  final String name;
  final double accruedAmount;
  final double totalAmount;
  final bool isDueToday;
  final DateTime nextDue;
  final VoidCallback onTap;

  const ExpenseListItem({
    super.key,
    required this.name,
    required this.accruedAmount,
    required this.totalAmount,
    required this.isDueToday,
    required this.nextDue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: isDueToday
          ? Icon(Icons.warning, color: AppColors.accentRed)
          : Icon(Icons.attach_money, color: AppColors.accentTeal),
      title: Text(name.isEmpty ? '(Unnamed)' : name),
      subtitle: Text(
        '${Currency.format(accruedAmount)} / ${Currency.format(totalAmount)}',
      ),
      trailing: Text(
        _getDueDateText(),
        style: TextStyle(
          fontSize: AppTheme.fontSizeM,
          fontWeight: FontWeight.bold,
          color: isDueToday
              ? AppColors.accentRed
              : AppColors.of(
                  context,
                ).textSecondary, // Changed from Colors.black54
        ),
      ),
      onTap: onTap,
    );
  }

  String _getDueDateText() {
    final today = DateUtil.today();
    final tomorrow = today.add(const Duration(days: 1));

    if (nextDue == today) {
      return 'Today';
    } else if (nextDue == tomorrow) {
      return 'Tomorrow';
    } else if (nextDue.isBefore(DateUtil.addWeeks(today, 1))) {
      // Due this week - show day of week
      const days = [
        'Monday',
        'Tueday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      return days[nextDue.weekday - 1];
    } else {
      return '${nextDue.month}/${nextDue.day}';
    }
  }
}
