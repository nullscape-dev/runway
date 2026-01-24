import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  // Colors
  final Color positive;
  final Color neutral;
  final Color negative;
  final Color highlight;

  Gradient get gradient => LinearGradient(
    colors: [neutral, positive],
    begin: Alignment.topCenter,
    end: Alignment.bottomRight,
    stops: [0.0, 0.35],
  );

  const AppColors({
    required this.positive,
    required this.neutral,
    required this.negative,
    required this.highlight,
  });

  @override
  ThemeExtension<AppColors> copyWith({
    Color? positive,
    Color? neutral,
    Color? negative,
    Color? highlight,
  }) {
    return AppColors(
      positive: positive ?? this.positive,
      neutral: neutral ?? this.neutral,
      negative: negative ?? this.negative,
      highlight: highlight ?? this.highlight,
    );
  }

  @override
  ThemeExtension<AppColors> lerp(
    covariant ThemeExtension<AppColors>? other,
    double t,
  ) {
    if (other is! AppColors) return this;
    return AppColors(
      positive: Color.lerp(positive, other.positive, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
    );
  }
}
