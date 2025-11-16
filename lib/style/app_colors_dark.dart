import 'package:flutter/material.dart';

sealed class AppColorsDark {
  // Colors
  static const Color background = Colors.black;
  static const Color surface = Color(0xFF1A1A1A);
  static const Color primary = Colors.white;
  static final Color secondary = Color(0xD9FFFFFF);
  static final Color tertiary = Colors.white60;
  static final Color border = Colors.grey.shade900;

  // Text colors
  static const Color textPrimary = primary;
  static final Color textSecondary = secondary;
  static final Color textTertiary = tertiary;
}
