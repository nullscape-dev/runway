import 'package:flutter/material.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/style/app_colors_dark.dart';

sealed class Messages {
  static void info(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: Duration(milliseconds: 1250)),
    );
  }

  static void error(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: AppColorsDark.textPrimary),
        ),
        backgroundColor: context.accents.negative,
        duration: Duration(milliseconds: 1500),
      ),
    );
  }
}
