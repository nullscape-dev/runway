import 'package:flutter/material.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/expense_snapshot.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/dialogs.dart';
import 'package:runway/utils/formats.dart';

class ExpenseListItem extends StatelessWidget {
  @override
  // ignore: overridden_fields
  final Key key;

  final ExpenseSnapshot es;
  final bool isFirst;
  final bool isPremium;
  final void Function() onTap;
  final void Function() onIconTap;
  final void Function() onDismiss;

  String get name => es.expense.name;
  double get amount => es.expense.amount;

  ExpenseDueState get due {
    if (es.expense.isOverdue) {
      return ExpenseDueState.overdue;
    } else if (es.nextDue.isDate(DateTimeExt.today())) {
      return ExpenseDueState.due;
    } else {
      return ExpenseDueState.upcoming;
    }
  }

  const ExpenseListItem({
    required this.key,
    required this.es,
    required this.isFirst,
    required this.isPremium,
    required this.onTap,
    required this.onIconTap,
    required this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: key,
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await Dialogs.confirmDeletion(context, name);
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
      child: _buildItem(context),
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
          InkWell(
            onTap: isPremium ? onIconTap : onTap,
            child: switch (due) {
              ExpenseDueState.overdue => Icon(
                Icons.warning_rounded,
                color: AppColors.negative,
                size: AppTheme.fontSizeXL,
              ),
              ExpenseDueState.due => Icon(
                isPremium ? es.expense.category.icon : Icons.schedule,
                color: AppColors.negative,
                size: AppTheme.fontSizeXL,
              ),
              ExpenseDueState.upcoming => Icon(
                (isPremium ? es.expense.category : Category.none).icon,
                color: context.colors.secondary,
                size: AppTheme.fontSizeXL,
              ),
            },
          ),
          SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: InkWell(
              onTap: onTap,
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
                  Text(Formats.currency(amount)),
                ],
              ),
            ),
          ),
          Text(
            _getDueDateText(),
            style: TextStyle(
              fontSize: AppTheme.fontSizeM,
              fontWeight: FontWeight.w500,
              color: due != ExpenseDueState.upcoming
                  ? AppColors.negative
                  : context.colors.tertiary,
            ),
          ),
          SizedBox(width: AppTheme.spacingXXS),
        ],
      ),
    );
  }

  String _getDueDateText() {
    if (due == ExpenseDueState.overdue) return 'Overdue';
    if (due == ExpenseDueState.due) return 'Today';

    final today = DateTimeExt.today();
    final tomorrow = today.add(const Duration(days: 1));

    if (es.nextDue == tomorrow) {
      return 'Tomorrow';
    } else if (es.nextDue.isBefore(Period.weekly.step(today, 1))) {
      // Due this week - show day of week
      const days = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      return days[es.nextDue.weekday - 1];
    } else {
      return Formats.date(es.nextDue);
    }
  }
}

enum ExpenseDueState { upcoming, due, overdue }
