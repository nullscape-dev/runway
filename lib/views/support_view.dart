import 'package:flutter/material.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/privacy_and_terms.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/messages.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportView extends StatefulWidget {
  const SupportView({super.key});

  @override
  State<SupportView> createState() => _SupportViewState();
}

class _SupportViewState extends State<SupportView> {
  @override
  Widget build(BuildContext context) {
    return RunwayScaffold(
      view: RunwayView.settings,
      navigationButton: NavigationButton.back,
      title: 'Support',
      background: AppColors.positive,
      actions: [
        FloatingIconButton(
          icon: Icons.email_outlined,
          onPressed: () async {
            final Uri email = Uri(
              scheme: 'mailto',
              path: 'support@nullscape.dev',
              queryParameters: {
                'subject': 'Runway Support Request',
                'body': 'What issue are you having with the app?\n',
              },
            );

            if (await canLaunchUrl(email)) {
              await launchUrl(email);
            } else if (context.mounted) {
              Messages.error(
                context,
                'Couldn\'t open the email app, email support@nullscape.dev',
              );
            }
          },
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingS),
        child: ContentSheet(
          child: Padding(
            padding: EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Spacer(),
                PrivacyAndTerms(color: AppColors.of(context).textPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
