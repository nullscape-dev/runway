import 'package:flutter/material.dart';
import 'package:runway/style/app_theme.dart';

class OnboardingPage extends StatelessWidget {
  final void Function()? onContinue;
  final String continueText;
  final Widget child;

  const OnboardingPage({
    super.key,
    required this.onContinue,
    this.continueText = 'Continue',
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Theme(
          data: AppTheme.buildTheme(Brightness.dark),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
            child: child,
          ),
        ),
        Positioned(
          bottom: AppTheme.spacingL,
          left: AppTheme.spacingL,
          right: AppTheme.spacingL,
          child: ElevatedButton(
            onPressed: onContinue,
            style: ButtonStyle(elevation: WidgetStateProperty.all<double>(0.0)),
            child: Text(continueText),
          ),
        ),
      ],
    );
  }
}
