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

sealed class AppColorsDark {
  // Colors
  static const Color surface = Color(0xFF101010);
  static const Color primary = Colors.white;
  static const Color secondary = Color(0xB4FFFFFF);
  static const Color tertiary = Color(0x5AFFFFFF);

  // Text colors
  static const Color textPrimary = primary;
  static const Color textSecondary = secondary;
  static const Color textTertiary = tertiary;
}

sealed class AppColorsLight {
  // Colors
  static const Color surface = Color(0xFFDFDFDF);
  static const Color primary = Colors.black;
  static const Color secondary = Color(0xB4000000);
  static const Color tertiary = Color(0x5A000000);

  // Text colors
  static const Color textPrimary = primary;
  static const Color textSecondary = secondary;
  static const Color textTertiary = tertiary;
}

extension AppColorsGetter on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  AppColors get accents => Theme.of(this).extension<AppColors>()!;
}
