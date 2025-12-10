import 'package:flutter/material.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_colors_light.dart';

class AppColors {
  // Accent colors
  static final Color positive = Color.fromARGB(255, 108, 92, 224);
  static final Color negative = Color.fromARGB(255, 207, 79, 109);
  static final Gradient defaultGradient = LinearGradient(
    colors: [Color.fromARGB(255, 82, 115, 255), AppColors.positive],
    begin: Alignment.topCenter,
    end: Alignment.bottomRight,
    stops: [0.0, 0.35],
  );

  // Colors
  final Color background;
  final Color surface;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color highlight;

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
    this.highlight,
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
          AppColorsDark.highlight,
        );

      case Brightness.light:
        return AppColors(
          AppColorsLight.background,
          AppColorsLight.surface,
          AppColorsLight.primary,
          AppColorsLight.secondary,
          AppColorsLight.tertiary,
          AppColorsLight.highlight,
        );
    }
  }
}
