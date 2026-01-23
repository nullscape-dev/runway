import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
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

  const AppColors({required this.highlight});

  @override
  ThemeExtension<AppColors> copyWith({Color? highlight}) {
    return AppColors(highlight: highlight ?? this.highlight);
  }

  @override
  ThemeExtension<AppColors> lerp(
    covariant ThemeExtension<AppColors>? other,
    double t,
  ) {
    if (other is! AppColors) return this;
    return AppColors(highlight: Color.lerp(highlight, other.highlight, t)!);
  }
}
