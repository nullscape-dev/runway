import 'package:material_ui/material_ui.dart';
import 'package:runway/components/info_tool_tip.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class DashboardItem extends StatelessWidget {
  final String label;
  final String content;
  final String? tip;

  const DashboardItem({
    super.key,
    required this.label,
    required this.content,
    this.tip,
  });

  @override
  Widget build(BuildContext context) {
    final widget = Text(
      '$label: $content',
      style: TextStyle(
        fontSize: AppTheme.fontSizeL,
        color: context.accents.onPositiveSecondary,
      ),
    );

    if (tip == null) {
      return widget;
    } else {
      return InfoToolTip(
        tip: tip!,
        footer: 'Not financial advice, informational only',
        child: widget,
      );
    }
  }
}
