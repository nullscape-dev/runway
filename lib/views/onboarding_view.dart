import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/onboarding/account_setup_page.dart';
import 'package:runway/components/onboarding/legal_page.dart';
import 'package:runway/components/onboarding/welcome_page.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/database.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _controller = PageController();

  @override
  Widget build(BuildContext context) {
    return RunwayScaffold(
      view: RunwayView.onboarding,
      gradient: context.accents.gradient,
      displayAppBar: false,
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              physics: NeverScrollableScrollPhysics(),
              children: [
                WelcomePage(onContinue: _nextPage),
                LegalPage(onContinue: _nextPage),
                AccountSetupPage(
                  onContinue: (schedule, income) async {
                    final account = context.read<AccountState>().current;
                    account.paySchedule = schedule;
                    account.income = income;
                    await Database.accounts.save(account);

                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, '/home');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _nextPage() {
    _controller.nextPage(
      duration: Duration(milliseconds: 250),
      curve: Curves.easeInOutCubic,
    );
  }
}
