import 'package:flutter/material.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/currency.dart';

class ExpenseListItem extends StatelessWidget {
  @override
  // ignore: overridden_fields
  final Key key;

  final String name;
  final double accruedAmount;
  final double totalAmount;
  final bool isDueToday;
  final DateTime nextDue;
  final bool isFirst;
  final void Function() onTap;
  final void Function() onDismiss;

  const ExpenseListItem({
    required this.key,
    required this.name,
    required this.accruedAmount,
    required this.totalAmount,
    required this.isDueToday,
    required this.nextDue,
    required this.isFirst,
    required this.onTap,
    required this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: key,
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.of(context).surface,
            title: Text('Delete $name?'),
            content: Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.of(context).textPrimary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'Delete',
                  style: TextStyle(color: AppColors.negative),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(
          top: isFirst ? AppTheme.spacingS : 0,
          right: AppTheme.spacingL,
        ),
        color: AppColors.negative,
        child: Icon(
          Icons.delete,
          color: AppColorsDark.textPrimary,
          size: AppTheme.fontSizeL,
        ),
      ),
      child: InkWell(onTap: onTap, child: _buildItem(context)),
    );
  }

  Widget _buildItem(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingL,
        vertical: AppTheme.spacingM,
      ).copyWith(top: isFirst ? AppTheme.spacingL : AppTheme.spacingM),
      child: Row(
        children: [
          isDueToday
              ? Icon(
                  Icons.schedule,
                  color: AppColors.negative,
                  size: AppTheme.fontSizeXL,
                )
              : Icon(
                  Icons.attach_money,
                  color: AppColors.of(context).textSecondary,
                  size: AppTheme.fontSizeXL,
                ),
          SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? '[NULL]' : name,
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeL,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(Currency.format(totalAmount)),
              ],
            ),
          ),
          Text(
            _getDueDateText(),
            style: TextStyle(
              fontSize: AppTheme.fontSizeM,
              fontWeight: FontWeight.w500,
              color: isDueToday
                  ? AppColors.negative
                  : AppColors.of(context).textTertiary,
            ),
          ),
          SizedBox(width: AppTheme.spacingXXS),
        ],
      ),
    );
  }

  String _getDueDateText() {
    final today = DateTimeExt.today();
    final tomorrow = today.add(const Duration(days: 1));

    if (nextDue == today) {
      return 'Today';
    } else if (nextDue == tomorrow) {
      return 'Tomorrow';
    } else if (nextDue.isBefore(Period.weekly.step(today, 1))) {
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
