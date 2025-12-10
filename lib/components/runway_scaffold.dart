import 'package:flutter/material.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class RunwayScaffold extends StatelessWidget {
  final RunwayView view;
  final List<Widget> actions;
  final bool showBack;
  final String title;
  final Widget? body;

  const RunwayScaffold({
    super.key,
    required this.view,
    this.actions = const [],
    this.showBack = false,
    this.title = '',
    this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      drawer: RunwayDrawer(view: view),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(255, 82, 115, 255),
                    AppColors.positive,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.35],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(
                    AppTheme.spacingM,
                  ).copyWith(bottom: 0),
                  child: Row(
                    children: [
                      Builder(
                        builder: (context) => FloatingIconButton(
                          icon: showBack ? Icons.arrow_back : Icons.menu,
                          onPressed: () {
                            if (showBack) {
                              Navigator.pop(context);
                            } else {
                              Scaffold.of(context).openDrawer();
                            }
                          },
                        ),
                      ),
                      SizedBox(width: AppTheme.spacingM),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeXL,
                          fontWeight: AppTheme.fontWeightBold,
                          color: AppColorsDark.textPrimary,
                        ),
                      ),
                      Spacer(),
                      ...actions,
                    ],
                  ),
                ),
                if (body != null) Expanded(child: body!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
