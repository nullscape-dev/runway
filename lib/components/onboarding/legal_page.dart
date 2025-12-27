import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:runway/components/onboarding/info_text.dart';
import 'package:runway/components/onboarding/onboarding_page.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class LegalPage extends StatelessWidget {
  final void Function() onContinue;

  const LegalPage({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      onContinue: onContinue,
      continueText: 'Accept and Continue',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Privacy and\nTerms',
            style: TextStyle(
              color: AppColorsDark.textPrimary,
              fontSize: AppTheme.fontSizeXXXL,
              fontWeight: AppTheme.fontWeightBold,
              height: 1.15,
            ),
          ),
          SizedBox(height: AppTheme.spacingXXL),
          InfoText(
            icon: Icons.cloud_off,
            text: 'Local-first storage, optional cloud backup',
          ),
          InfoText(
            icon: Icons.block,
            text: 'No ads, no tracking, no selling your data',
          ),
          InfoText(
            icon: Icons.info_outline,
            text: 'Not financial advice - informational tool only',
          ),
          SizedBox(height: AppTheme.spacingXXL),
          RichText(
            text: TextSpan(
              style: TextStyle(
                color: AppColorsDark.textPrimary,
                fontSize: AppTheme.fontSizeM,
                fontFamily: 'EncodeSansSemiCondensed',
              ),
              children: [
                TextSpan(text: 'Read our '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: TextStyle(decoration: TextDecoration.underline),
                  recognizer: _buildLinkRecognizer(
                    'https://runway.nullscape.dev/privacy',
                  ),
                ),
                TextSpan(text: ' and '),
                TextSpan(
                  text: 'Terms of Service',
                  style: TextStyle(decoration: TextDecoration.underline),
                  recognizer: _buildLinkRecognizer(
                    'https://runway.nullscape.dev/terms',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TapGestureRecognizer _buildLinkRecognizer(String url) {
    return TapGestureRecognizer()
      ..onTap = () async {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      };
  }
}
