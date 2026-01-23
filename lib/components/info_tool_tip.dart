import 'package:flutter/material.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class InfoToolTip extends StatelessWidget {
  final String tip;
  final String footer;
  final Widget child;

  const InfoToolTip({
    super.key,
    required this.tip,
    required this.footer,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showInfoSheet(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          SizedBox(width: AppTheme.spacingXXS),
          Padding(
            padding: const EdgeInsets.only(top: 1.0),
            child: Icon(
              Icons.info_outline,
              size: AppTheme.fontSizeS,
              color: AppColorsDark.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tip, style: TextStyle(fontSize: AppTheme.fontSizeL)),
              SizedBox(height: AppTheme.spacingXXL),
              Text(
                footer,
                style: TextStyle(
                  color: context.colors.tertiary,
                  fontSize: AppTheme.fontSizeM,
                  fontWeight: AppTheme.fontWeightMedium,
                ),
              ),
              SizedBox(height: AppTheme.spacingM),
            ],
          ),
        ),
      ),
    );
  }
}
