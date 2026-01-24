import 'package:flutter/material.dart';
import 'package:runway/style/app_colors.dart';

enum ColorSet {
  runway(
    positive: Color.fromARGB(255, 108, 92, 224),
    neutral: Color.fromARGB(255, 82, 115, 255),
    negative: Color(0xFFCF4F6D),
    textPositive: Color.fromARGB(255, 108, 92, 224),
  ),
  aqua(
    positive: Color(0xFF35D3DE),
    neutral: Color(0xFF0ACEFF),
    negative: Color(0xFFDB575B),
    textPositive: Color(0xFF1FB6C1),
    onPositive: AppColorsLight.primary,
    onPositiveSecondary: AppColorsLight.secondary,
  );

  final Color positive;
  final Color neutral;
  final Color negative;
  final Color textPositive;
  final Color onPositive;
  final Color onPositiveSecondary;
  final Color onNegative;

  Gradient get gradient => buildGradient(positive, neutral);

  const ColorSet({
    required this.positive,
    required this.neutral,
    required this.negative,
    required this.textPositive,
    this.onPositive = AppColorsDark.primary,
    this.onPositiveSecondary = AppColorsDark.secondary,
    // ignore: unused_element_parameter
    this.onNegative = AppColorsDark.primary,
  });

  static Gradient buildGradient(Color positive, Color neutral) {
    return LinearGradient(
      colors: [neutral, positive],
      begin: Alignment.topCenter,
      end: Alignment.bottomRight,
      stops: [0.0, 0.35],
    );
  }
}
