import 'package:flutter/material.dart';
import 'package:runway/components/info_tool_tip.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/formats.dart';

class Dashboard extends StatelessWidget {
  final Snapshot snapshot;
  final double requiredIncome;
  final String duePhrase;

  const Dashboard({
    super.key,
    required this.snapshot,
    required this.requiredIncome,
    required this.duePhrase,
  });

  @override
  Widget build(BuildContext context) {
    var income = snapshot.account.income - requiredIncome;
    var incomePhrase = 'Estimated Margin';
    var incomeTip =
        'Estimated Margin is the extra money you\'ll have on your next paycheck.';
    if (income <= 0) {
      income *= -1;
      incomePhrase = 'Target Income';
      incomeTip =
          'Target Income is the money you\'ll need on your next paycheck to stay on track with Target Balance.';
    }

    return Column(
      children: [
        InfoToolTip(
          tip:
              'Target Balance is how much you need today to pay this and future cycle\'s bills on time. Includes a small safety buffer.',
          footer: 'Not financial advice, informational only',
          child: Text(
            'Target Balance',
            style: TextStyle(
              fontSize: AppTheme.fontSizeL,
              color: AppColorsDark.textSecondary,
            ),
          ),
        ),
        SizedBox(height: AppTheme.spacingS),
        Text(
          Formats.currencyInt(snapshot.requiredBalance.ceil()),
          style: TextStyle(
            fontSize: AppTheme.fontSizeXXXL,
            fontWeight: AppTheme.fontWeightBold,
            letterSpacing: 3,
            color: AppColorsDark.textPrimary,
          ),
        ),
        SizedBox(height: AppTheme.spacingXL),
        Text(
          'Due $duePhrase: ${Formats.currency(snapshot.totalDue + snapshot.totalOverdue)}',
          style: TextStyle(
            fontSize: AppTheme.fontSizeL,
            color: AppColorsDark.textSecondary,
          ),
        ),
        SizedBox(height: AppTheme.spacingS),
        InfoToolTip(
          tip: incomeTip,
          footer: 'Not financial advice, informational only',
          child: Text(
            '$incomePhrase: ${Formats.currency(income)}',
            style: TextStyle(
              fontSize: AppTheme.fontSizeL,
              color: AppColorsDark.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
