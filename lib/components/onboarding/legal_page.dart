import 'package:material_ui/material_ui.dart';
import 'package:runway/components/onboarding/info_text.dart';
import 'package:runway/components/onboarding/onboarding_page.dart';
import 'package:runway/components/privacy_and_terms.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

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
              color: context.accents.onPositive,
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
          PrivacyAndTerms(color: context.accents.onPositive, prefix: true),
        ],
      ),
    );
  }
}
