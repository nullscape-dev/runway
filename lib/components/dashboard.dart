import 'package:flutter/material.dart';
import 'package:runway/models/snapshot.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/currency.dart';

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
    return Column(
      children: [
        Text(
          'Target Balance',
          style: TextStyle(
            fontSize: AppTheme.fontSizeL,
            color: AppColorsDark.textSecondary,
          ),
        ),
        SizedBox(height: AppTheme.spacingS),
        Text(
          Currency.formatInt(snapshot.requiredBalance.ceil()),
          style: TextStyle(
            fontSize: AppTheme.fontSizeXXXL,
            fontWeight: AppTheme.fontWeightBold,
            letterSpacing: 3,
            color: AppColorsDark.textPrimary,
          ),
        ),
        SizedBox(height: AppTheme.spacingXL),
        Text(
          'Due $duePhrase: ${Currency.format(snapshot.totalDue)}',
          style: TextStyle(
            fontSize: AppTheme.fontSizeL,
            color: AppColorsDark.textSecondary,
          ),
        ),
        SizedBox(height: AppTheme.spacingS),
        Text(
          'Minimum Income: ${Currency.format(requiredIncome)}',
          style: TextStyle(
            fontSize: AppTheme.fontSizeL,
            color: AppColorsDark.textSecondary,
          ),
        ),
      ],
    );
  }
}
