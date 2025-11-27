import 'package:flutter/material.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class RunwayScaffold extends StatelessWidget {
  final Widget body;
  final List<Widget> actions;

  const RunwayScaffold({
    super.key,
    required this.body,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingM,
                    vertical: AppTheme.spacingS,
                  ).copyWith(bottom: 0),
                  child: Row(
                    children: [
                      FloatingIconButton(icon: Icons.menu, onPressed: () {}),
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
