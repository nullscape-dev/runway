import 'package:material_ui/material_ui.dart';
import 'package:runway/components/info_tool_tip.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class Dashboard extends StatelessWidget {
  final String heroLabel;
  final String heroContent;
  final String heroTip;
  final List<Widget> children;

  const Dashboard({
    super.key,
    required this.heroLabel,
    required this.heroContent,
    required this.heroTip,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InfoToolTip(
          tip: heroTip,
          footer: 'Not financial advice, informational only',
          child: Text(
            heroLabel,
            style: TextStyle(
              fontSize: AppTheme.fontSizeL,
              color: context.accents.onPositiveSecondary,
            ),
          ),
        ),
        SizedBox(height: AppTheme.spacingS),
        Text(
          heroContent,
          style: TextStyle(
            fontSize: AppTheme.fontSizeXXXL,
            fontWeight: AppTheme.fontWeightBold,
            letterSpacing: 3,
            color: context.accents.onPositive,
          ),
        ),
        SizedBox(height: AppTheme.spacingXL),
        for (int i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppTheme.spacingS),
          children[i],
        ],
      ],
    );
  }
}
