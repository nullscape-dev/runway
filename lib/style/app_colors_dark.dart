import 'package:flutter/material.dart';

sealed class AppColorsDark {
  // Colors
  static const Color background = Color(0xFF101010);
  static const Color surface = Color(0xFF101010);
  static const Color primary = Colors.white;
  static final Color secondary = Color(0xB4FFFFFF);
  static final Color tertiary = Color(0x5AFFFFFF);
  static final Color highlight = Color(0x1AFFFFFF);

  // Text colors
  static const Color textPrimary = primary;
  static final Color textSecondary = secondary;
  static final Color textTertiary = tertiary;
}
