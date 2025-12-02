import 'package:flutter/material.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class RunwayScaffold extends StatelessWidget {
  final Widget body;
  final RunwayView view;
  final List<Widget> actions;

  const RunwayScaffold({
    super.key,
    required this.view,
    required this.body,
    this.actions = const [],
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
                  begin: AlignmentGeometry.topCenter,
                  end: AlignmentGeometry.bottomCenter,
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
                          icon: Icons.menu,
                          onPressed: () => Scaffold.of(context).openDrawer(),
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
        ],
      ),
    );
  }
}
