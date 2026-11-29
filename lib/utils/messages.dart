import 'package:material_ui/material_ui.dart';
import 'package:runway/style/app_colors.dart';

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
          style: TextStyle(color: context.accents.onNegative),
        ),
        backgroundColor: context.accents.negative,
        duration: Duration(milliseconds: 1500),
      ),
    );
  }
}
