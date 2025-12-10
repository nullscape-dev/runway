import 'package:flutter/material.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class ContentSheet extends StatelessWidget {
  final Widget child;

  const ContentSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.spacingXL),
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: AppColors.of(context).surface),
        child: SafeArea(child: child),
      ),
    );
  }
}
