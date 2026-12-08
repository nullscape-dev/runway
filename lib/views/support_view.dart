import 'package:material_ui/material_ui.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/faq_list_item.dart';
import 'package:runway/components/floating_icon_button.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/models/support_faq_repository.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/messages.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportView extends StatefulWidget {
  final Future<List<SupportFaqEntry>> Function() loadFaqs;

  const SupportView({super.key, this.loadFaqs = SupportFaqRepository.load});

  @override
  State<SupportView> createState() => _SupportViewState();
}

class _SupportViewState extends State<SupportView> {
  List<SupportFaqEntry> _faqs = [];
  bool _isLoading = true;
  bool _failedToLoad = false;

  @override
  void initState() {
    super.initState();
    _fetchFaqs();
  }

  Future<void> _fetchFaqs() async {
    try {
      _faqs = await widget.loadFaqs();
    } catch (_) {
      _failedToLoad = true;
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _email() async {
    final subject = Uri.encodeComponent('Runway Support Request');
    final Uri email = Uri.parse(
      'mailto:support@nullscape.dev?subject=$subject',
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
      background: context.accents.positive,
      actions: [
        FloatingIconButton(icon: Icons.email_outlined, onPressed: _email),
      ],
      isLoading: _isLoading,
      body: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingS),
        child: ContentSheet(
          child: _failedToLoad
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppTheme.spacingL),
                    child: Text(
                      'FAQs are unavailable. Email support@nullscape.dev for help.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: AppTheme.fontSizeL),
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: _faqs.length,
                  itemBuilder: (context, index) {
                    final faq = _faqs[index];
                    return FaqListItem(
                      question: faq.question,
                      answer: faq.answer,
                      isFirst: index == 0,
                    );
                  },
                ),
        ),
      ),
    );
  }
}
