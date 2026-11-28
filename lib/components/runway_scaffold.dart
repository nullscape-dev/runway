import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_loading_indicator.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class RunwayScaffold extends StatelessWidget {
  final RunwayView view;
  final List<Widget> actions;
  final NavigationButton navigationButton;
  final String title;
  final Widget? titleWidget;
  final bool displayAppBar;
  final bool isLoading;

  final Color? background;
  final Gradient? gradient;

  final Widget body;

  const RunwayScaffold({
    super.key,
    required this.view,
    required this.body,
    this.actions = const [],
    this.navigationButton = NavigationButton.menu,
    this.title = '',
    this.titleWidget,
    this.displayAppBar = true,
    this.isLoading = false,
    this.gradient,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      drawer: RunwayDrawer(view: view),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(gradient: gradient, color: background),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                if (displayAppBar)
                  Padding(
                    padding: const EdgeInsets.all(
                      AppTheme.spacingM,
                    ).copyWith(bottom: 0),
                    child: Row(
                      children: [
                        Builder(
                          builder: (context) => FloatingIconButton(
                            icon: navigationButton == NavigationButton.back
                                ? Icons.arrow_back
                                : Icons.menu,
                            onPressed: () {
                              if (navigationButton == NavigationButton.back) {
                                Navigator.pop(context);
                              } else {
                                Scaffold.of(context).openDrawer();
                              }
                            },
                          ),
                        ),
                        SizedBox(width: AppTheme.spacingM),
                        titleWidget ??
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeXL,
                                fontWeight: AppTheme.fontWeightBold,
                                color: context.accents.onPositive,
                              ),
                            ),
                        Spacer(),
                        ...actions,
                      ],
                    ),
                  ),
                Expanded(child: body),
              ],
            ),
          ),

          if (isLoading)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.4),
                  child: Center(child: RunwayLoadingIndicator()),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum NavigationButton { back, menu }
