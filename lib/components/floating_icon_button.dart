import 'package:flutter/material.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class FloatingIconButton extends StatelessWidget {
  final IconData icon;
  final void Function() onPressed;

  const FloatingIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            splashColor: AppColors.of(context).tertiary,
            highlightColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingS),
              child: Center(child: Icon(icon, size: AppTheme.fontSizeXL)),
            ),
          ),
        ),
      ),
    );
  }
}
