import 'package:flutter/material.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class RunwayDrawerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final void Function()? onTap;

  const RunwayDrawerButton({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (onTap == null || selected) {
      return _buildBase(context);
    } else {
      return InkWell(onTap: onTap, child: _buildBase(context));
    }
  }

  Widget _buildBase(BuildContext context) {
    return Container(
      color: selected ? AppColors.of(context).highlight : null,
      child: Padding(
        padding: EdgeInsets.all(AppTheme.spacingM),
        child: Row(
          children: [
            Icon(
              icon,
              color: context.colors.primary,
              size: AppTheme.fontSizeXL,
            ),
            SizedBox(width: AppTheme.spacingM),
            Text(
              label,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeXL,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
