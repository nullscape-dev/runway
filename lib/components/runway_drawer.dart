import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:runway/components/runway_drawer_button.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class RunwayDrawer extends StatelessWidget {
  final RunwayView view;

  const RunwayDrawer({super.key, required this.view});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.of(context).surface,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              color: AppColors.positive,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.all(AppTheme.spacingM).copyWith(left: 10),
                  child: Row(
                    children: [
                      SvgPicture.asset('assets/svgs/logo.svg', width: 36),
                      SizedBox(width: 10),
                      Text(
                        'Runway',
                        style: const TextStyle(
                          color: AppColorsDark.textPrimary,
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
            // RunwayDrawerButton(
            //   icon: Icons.date_range_rounded,
            //   label: 'Runway',
            //   selected: view == RunwayView.runway,
            //   onTap: _buildNavigator(context, '/', true),
            // ),
            // RunwayDrawerButton(
            //   icon: Icons.show_chart,
            //   label: 'Outlook',
            //   selected: view == RunwayView.projection,
            //   onTap: _buildNavigator(context, '/', true),
            // ),
            Spacer(),
            RunwayDrawerButton(
              icon: Icons.settings_rounded,
              label: 'Settings',
              selected: view == RunwayView.settings,
              onTap: _buildNavigator(context, '/settings', false),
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

enum RunwayView { home, onboarding, runway, projection, settings }
