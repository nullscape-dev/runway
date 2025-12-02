import 'package:flutter/material.dart';

sealed class AppColorsLight {
  // Colors
  static const Color background = Color(0xFFDFDFDF);
  static final Color surface = Color(0xFFDFDFDF);
  static const Color primary = Colors.black;
  static final Color secondary = Color(0xB4000000);
  static final Color tertiary = Color(0x5A000000);
  static final Color highlight = Color(0x1A000000);

  // Text colors
  static const Color textPrimary = primary;
  static final Color textSecondary = secondary;
  static final Color textTertiary = tertiary;
}
