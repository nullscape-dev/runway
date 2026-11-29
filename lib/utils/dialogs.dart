import 'package:material_ui/material_ui.dart';
import 'package:runway/style/app_colors.dart';

sealed class Dialogs {
  static Future<bool> confirmDeletion(
    BuildContext context,
    String name, {
    String? message,
  }) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.colors.surface,
        title: Text('Delete $name?'),
        content: Text(message ?? 'This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: context.colors.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(color: context.accents.negative),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> alert(
    BuildContext context,
    String title,
    String message,
  ) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.colors.surface,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}
