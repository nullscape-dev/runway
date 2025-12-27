import 'package:flutter/material.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class InfoText extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoText({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColorsDark.textPrimary,
            size: AppTheme.fontSizeXXL,
          ),
          SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColorsDark.textPrimary,
                fontSize: AppTheme.fontSizeL,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
