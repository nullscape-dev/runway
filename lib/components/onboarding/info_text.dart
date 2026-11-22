import 'package:material_ui/material_ui.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class InfoText extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoText({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS),
      child: Row(
        children: [
          Icon(
            icon,
            color: context.accents.onPositive,
            size: AppTheme.fontSizeXXL,
          ),
          SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: context.accents.onPositive,
                fontSize: AppTheme.fontSizeL,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
