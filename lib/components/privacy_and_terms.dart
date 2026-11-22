import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:runway/style/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyAndTerms extends StatelessWidget {
  final Color color;
  final bool prefix;

  const PrivacyAndTerms({super.key, required this.color, this.prefix = false});

  TapGestureRecognizer _buildLinkRecognizer(String url) {
    return TapGestureRecognizer()
      ..onTap = () async {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      };
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          color: color,
          fontSize: AppTheme.fontSizeM,
          fontFamily: 'EncodeSansSemiCondensed',
        ),
        children: [
          if (prefix) TextSpan(text: 'Read our '),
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
    );
  }
}
