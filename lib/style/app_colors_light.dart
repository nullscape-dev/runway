import 'package:flutter/material.dart';

sealed class AppColorsLight {
  // Colors
  static const Color background = Colors.white;
  static final Color surface = Colors.grey.shade100;
  static const Color primary = Colors.black;
  static final Color secondary = Colors.black54;
  static final Color tertiary = Colors.black45;
  static final Color border = Colors.grey.shade300;

  // Text colors
  static const Color textPrimary = primary;
  static final Color textSecondary = secondary;
  static final Color textTertiary = tertiary;
}
