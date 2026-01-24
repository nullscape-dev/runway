import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/models/supa.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/dialogs.dart';
import 'package:runway/utils/messages.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserView extends StatefulWidget {
  const UserView({super.key});

  @override
  State<UserView> createState() => _UserViewState();
}

class _UserViewState extends State<UserView> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _signout() async {
    try {
      setState(() => _isLoading = true);
      await Supa.client.auth.signOut();
      await Premium.instance.refresh(force: true);
      if (mounted) {
        Navigator.pop(context);
      }
    } on AuthApiException catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        Messages.error(context, e.message);
      }
    }
  }

  Future<void> _delete() async {
    Dialogs.alert(
      context,
      'Delete Account',
      'To delete your account, contact:\nsupport@nullscape.dev\n\nTo delete financial data, clear app storage or uninstall.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return RunwayScaffold(
      view: RunwayView.premium,
      navigationButton: NavigationButton.back,
      title: 'My Account',
      background: context.accents.positive,
      isLoading: _isLoading,
      body: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingS),
        child: ContentSheet(
          child: Padding(
            padding: EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'EMAIL: ${Supa.user?.email}',
                  style: TextStyle(fontSize: AppTheme.fontSizeL),
                ),
                Text(
                  'PREMIUM: ${context.watch<Premium>().isActiveLazy() ? 'active' : 'none'}',
                  style: TextStyle(fontSize: AppTheme.fontSizeL),
                ),
                Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _delete,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(
                        context.accents.negative,
                      ),
                    ),
                    child: const Text(
                      'Delete Account',
                      style: TextStyle(
                        color: AppColorsDark.textPrimary,
                        fontSize: AppTheme.fontSizeM,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingM),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _signout,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(
                        context.accents.positive,
                      ),
                    ),
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(
                        color: AppColorsDark.textPrimary,
                        fontSize: AppTheme.fontSizeM,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
