import 'package:material_ui/material_ui.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class AccountTitle extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const AccountTitle({super.key, required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.spacingXS),
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 190),
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeXL,
                    fontWeight: AppTheme.fontWeightBold,
                    color: context.accents.onPositive,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingXXS),
              Icon(
                Icons.expand_more,
                color: context.accents.onPositive,
                size: AppTheme.fontSizeXL,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
