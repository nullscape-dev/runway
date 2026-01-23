import 'package:flutter/material.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_colors_light.dart';

class AppColors {
  // Accent colors
  static final Color positive = Color.fromARGB(255, 108, 92, 224);
  static final Color neutral = Color.fromARGB(255, 82, 115, 255);
  static final Color negative = Color.fromARGB(255, 207, 79, 109);
  static final Gradient defaultGradient = LinearGradient(
    colors: [AppColors.neutral, AppColors.positive],
    begin: Alignment.topCenter,
    end: Alignment.bottomRight,
    stops: [0.0, 0.35],
  );

  // Colors
  final Color highlight;

  AppColors(this.highlight);

  static AppColors of(BuildContext context) {
    Brightness brightness = Theme.brightnessOf(context);
    switch (brightness) {
      case Brightness.dark:
        return AppColors(AppColorsDark.highlight);

      case Brightness.light:
        return AppColors(AppColorsLight.highlight);
    }
  }
}
