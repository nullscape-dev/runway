import 'package:material_ui/material_ui.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class SettingsGroup extends StatelessWidget {
  final String header;
  final List<Widget> children;

  const SettingsGroup({
    super.key,
    required this.header,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          header,
          style: TextStyle(
            fontSize: AppTheme.fontSizeM,
            fontWeight: AppTheme.fontWeightMedium,
            letterSpacing: 1.5,
            color: context.accents.textPositive,
          ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        ...children,
        const SizedBox(height: AppTheme.spacingXL),
      ],
    );
  }
}
