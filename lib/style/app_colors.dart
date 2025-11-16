import 'package:flutter/material.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_colors_light.dart';

class AppColors {
  // Accent colors
  static final Color accentTeal = Colors.teal.shade500;
  static final Color accentRed = Colors.red.shade500;

  // Colors
  final Color background;
  final Color surface;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color border;

  // Text Colors
  Color get textPrimary => primary;
  Color get textSecondary => secondary;
  Color get textTertiary => tertiary;

  AppColors(
    this.background,
    this.surface,
    this.primary,
    this.secondary,
    this.tertiary,
    this.border,
  );

  static AppColors of(BuildContext context) {
    Brightness brightness = Theme.brightnessOf(context);
    switch (brightness) {
      case Brightness.dark:
        return AppColors(
          AppColorsDark.background,
          AppColorsDark.surface,
          AppColorsDark.primary,
          AppColorsDark.secondary,
          AppColorsDark.tertiary,
          AppColorsDark.border,
        );

      case Brightness.light:
        return AppColors(
          AppColorsLight.background,
          AppColorsLight.surface,
          AppColorsLight.primary,
          AppColorsLight.secondary,
          AppColorsLight.tertiary,
          AppColorsLight.border,
        );
    }
  }
}
