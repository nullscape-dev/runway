import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:runway/components/runway_drawer_button.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class RunwayDrawer extends StatelessWidget {
  final RunwayView view;

  const RunwayDrawer({super.key, required this.view});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.colors.surface,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              color: context.accents.positive,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.all(AppTheme.spacingM).copyWith(left: 10),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/svgs/logo.svg',
                        width: 36,
                        colorFilter: ColorFilter.mode(
                          context.accents.onPositive,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Runway',
                        style: TextStyle(
                          color: context.accents.onPositive,
                          fontSize: AppTheme.fontSizeXL,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            RunwayDrawerButton(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: view == RunwayView.home,
              onTap: _buildNavigator(context, '/home', true),
            ),
            RunwayDrawerButton(
              icon: Icons.request_quote,
              label: 'Bills',
              selected: view == RunwayView.expenses,
              onTap: _buildNavigator(context, '/expenses', true),
            ),
            Spacer(),
            RunwayDrawerButton(
              icon: Icons.auto_awesome,
              label: 'Runway+',
              selected: view == RunwayView.premium,
              onTap: _buildNavigator(context, '/premium', false),
            ),
            RunwayDrawerButton(
              icon: Icons.settings_rounded,
              label: 'Settings',
              selected: view == RunwayView.settings,
              onTap: _buildNavigator(context, '/settings', false),
            ),
            RunwayDrawerButton(
              icon: Icons.help_outline,
              label: 'Support',
              selected: view == RunwayView.settings,
              onTap: _buildNavigator(context, '/support', false),
            ),
          ],
        ),
      ),
    );
  }

  void Function() _buildNavigator(
    BuildContext context,
    String route,
    bool replace,
  ) {
    return () {
      Navigator.pop(context);
      if (replace) {
        Navigator.pushReplacementNamed(context, route);
      } else {
        Navigator.pushNamed(context, route);
      }
    };
  }
}

enum RunwayView { home, expenses, accounts, onboarding, premium, settings }
