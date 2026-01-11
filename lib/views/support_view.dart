import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/faq_list_item.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/models/supa.dart';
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
  List<Map<String, dynamic>> _faqs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFaqs();
  }

  Future<void> _fetchFaqs() async {
    _faqs = await Supa.client
        .from('faqs')
        .select()
        .order('order', ascending: true);
    setState(() => _isLoading = false);
  }

  Future<void> _email() async {
    final prefix = context.read<Premium>().isActiveLazy() ? '[PREMIUM] ' : '';
    final Uri email = Uri(
      scheme: 'mailto',
      path: 'support@nullscape.dev',
      queryParameters: {
        'subject': Uri.encodeComponent('${prefix}Runway Support Request'),
      },
    );

    if (await canLaunchUrl(email)) {
      await launchUrl(email);
    } else if (mounted) {
      Messages.error(
        context,
        'Couldn\'t open the email app, email support@nullscape.dev',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RunwayScaffold(
      view: RunwayView.settings,
      navigationButton: NavigationButton.back,
      title: 'Support',
      background: AppColors.positive,
      actions: [
        FloatingIconButton(icon: Icons.email_outlined, onPressed: _email),
      ],
      isLoading: _isLoading,
      body: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingS),
        child: ContentSheet(
          child: ListView.builder(
            itemCount: _faqs.length,
            itemBuilder: (context, index) {
              final faq = _faqs[index];
              return FaqListItem(
                question: faq['question'],
                answer: faq['answer'],
                isFirst: index == 0,
              );
            },
          ),
        ),
      ),
    );
  }
}
