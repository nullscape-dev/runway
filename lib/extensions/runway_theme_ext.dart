import 'package:flutter/material.dart';
import 'package:runway/style/app_colors.dart';

extension RunwayThemeExt on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  AppColors get accents => Theme.of(this).extension<AppColors>()!;
}
