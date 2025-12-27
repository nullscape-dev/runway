import 'dart:async';

import 'package:flutter/material.dart';
import 'package:runway/components/onboarding/info_text.dart';
import 'package:runway/components/onboarding/onboarding_page.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class WelcomePage extends StatefulWidget {
  final void Function() onContinue;

  const WelcomePage({super.key, required this.onContinue});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool _showHeader = false;
  bool _showFirst = false;
  bool _showSecond = false;
  bool _showThird = false;

  @override
  void initState() {
    super.initState();

    Timer(
      Duration(milliseconds: 1500),
      () => setState(() => _showFirst = true),
    );
    Timer(
      Duration(milliseconds: 3000),
      () => setState(() => _showSecond = true),
    );
    Timer(
      Duration(milliseconds: 4500),
      () => setState(() => _showThird = true),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _showHeader = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      onContinue: _showThird ? widget.onContinue : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSlide(
            offset: _showHeader ? Offset.zero : Offset(0, -0.5),
            duration: Durations.extralong4,
            curve: Curves.easeOutQuad,
            child: AnimatedOpacity(
              opacity: _showHeader ? 1 : 0,
              duration: Durations.extralong4,
              curve: Curves.easeOut,
              child: Text(
                'Welcome to\nRunway',
                style: TextStyle(
                  color: AppColorsDark.textPrimary,
                  fontSize: AppTheme.fontSizeXXXL,
                  fontWeight: AppTheme.fontWeightBold,
                  height: 1.15,
                ),
              ),
            ),
          ),
          SizedBox(height: AppTheme.spacingXXL),
          _buildBullet(Icons.autorenew, 'Add your bills once', _showFirst),
          _buildBullet(
            Icons.money_off,
            'Setup your pay cycle, not your income',
            _showSecond,
          ),
          _buildBullet(Icons.speed, 'See how much you need today', _showThird),
        ],
      ),
    );
  }

  Widget _buildBullet(IconData icon, String text, bool show) {
    return AnimatedOpacity(
      opacity: show ? 1 : 0,
      duration: Durations.long4,
      curve: Curves.easeOut,
      child: InfoText(icon: icon, text: text),
    );
  }
}
