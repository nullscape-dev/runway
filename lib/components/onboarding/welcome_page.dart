import 'dart:async';

import 'package:flutter/material.dart';
import 'package:runway/components/onboarding/onboarding_page.dart';
import 'package:runway/style/app_theme.dart';

class WelcomePage extends StatefulWidget {
  final void Function() onContinue;

  const WelcomePage({super.key, required this.onContinue});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool _showFirst = false;
  bool _showSecond = false;
  bool _showThird = false;

  @override
  void initState() {
    super.initState();

    Timer(Duration(milliseconds: 250), () => setState(() => _showFirst = true));
    Timer(
      Duration(milliseconds: 2000),
      () => setState(() => _showSecond = true),
    );
    Timer(
      Duration(milliseconds: 3750),
      () => setState(() => _showThird = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      onContinue: widget.onContinue,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to\nRunway',
            style: TextStyle(
              fontSize: AppTheme.fontSizeXXXL,
              fontWeight: AppTheme.fontWeightBold,
              height: 1.15,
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
      duration: Duration(milliseconds: 650),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS),
        child: Row(
          children: [
            Icon(icon, size: AppTheme.fontSizeXXL),
            SizedBox(width: AppTheme.spacingS),
            Expanded(
              child: Text(text, style: TextStyle(fontSize: AppTheme.fontSizeL)),
            ),
          ],
        ),
      ),
    );
  }
}
