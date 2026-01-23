import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/extensions/runway_theme_ext.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/models/supa.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';

class PremiumView extends StatefulWidget {
  const PremiumView({super.key});

  @override
  State<PremiumView> createState() => _PremiumViewState();
}

class _PremiumViewState extends State<PremiumView> {
  Future<void> _gotoSignin(BuildContext context) async {
    await Navigator.pushNamed(context, '/signin');
    setState(() {});
  }

  Future<void> _gotoMyAccount(BuildContext context) async {
    await Navigator.pushNamed(context, '/user');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    bool isAuthenticated = Supa.isAuthenticated;

    return RunwayScaffold(
      view: RunwayView.premium,
      navigationButton: NavigationButton.back,
      gradient: AppColors.defaultGradient,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
              bottom: AppTheme.spacingXXL,
              top: AppTheme.spacingL,
            ),
            child: Column(
              children: [
                Text(
                  'Runway+',
                  style: TextStyle(
                    color: AppColorsDark.textPrimary,
                    fontSize: AppTheme.fontSizeXXXL,
                    fontWeight: AppTheme.fontWeightBold,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: AppTheme.spacingS),
                Text(
                  context.watch<Premium>().isActiveLazy()
                      ? 'Subscribed'
                      : '\$5/month',
                  style: TextStyle(
                    color: AppColorsDark.textPrimary,
                    fontSize: AppTheme.fontSizeXL,
                    fontWeight: AppTheme.fontWeightMedium,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          // Expense list
          Expanded(
            child: ContentSheet(
              child: Padding(
                padding: EdgeInsets.all(AppTheme.spacingL),
                child: Column(
                  children: [
                    IntrinsicWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // _buildBullet(
                          //   Icons.cloud_outlined,
                          //   'Encrypted Cloud Backup',
                          // ),
                          // _buildBullet(
                          //   Icons.layers_outlined,
                          //   'Multiple Accounts',
                          // ),
                          _buildBullet(
                            Icons.filter_alt_outlined,
                            'Categories and Filters',
                          ),
                          _buildBullet(
                            Icons.headset_mic,
                            'Priority Email Support',
                          ),
                          Center(
                            child: Text(
                              '+',
                              style: TextStyle(fontSize: AppTheme.fontSizeXXL),
                            ),
                          ),
                          _buildBullet(Icons.coffee, 'Support Development'),
                        ],
                      ),
                    ),
                    Spacer(),
                    Text(
                      'No Ads, Privacy First.',
                      style: TextStyle(
                        color: context.colors.secondary,
                        fontSize: AppTheme.fontSizeM,
                      ),
                    ),
                    SizedBox(height: AppTheme.spacingS),
                    if (!isAuthenticated) _buildSignInButton(context),
                    if (isAuthenticated) _buildManageButtons(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBullet(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42),
          SizedBox(width: AppTheme.spacingL),
          Text(text, style: TextStyle(fontSize: AppTheme.fontSizeXL)),
        ],
      ),
    );
  }

  Widget _buildSignInButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _gotoSignin(context),
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(AppColors.positive),
        ),
        child: const Text(
          'Sign In',
          style: TextStyle(
            color: AppColorsDark.textPrimary,
            fontSize: AppTheme.fontSizeM,
          ),
        ),
      ),
    );
  }

  Widget _buildManageButtons(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: Opacity(
              opacity: 0.35,
              child: ElevatedButton(
                onPressed: null,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all<Color>(
                    AppColors.positive,
                  ),
                ),
                child: Text(
                  context.watch<Premium>().isActiveLazy()
                      ? 'Manage Subscription'
                      : 'Subscribe',
                  style: TextStyle(
                    color: AppColorsDark.textPrimary,
                    fontSize: AppTheme.fontSizeM,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _gotoMyAccount(context),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all<Color>(
                  AppColors.positive,
                ),
              ),
              child: const Text(
                'My Account',
                style: TextStyle(
                  color: AppColorsDark.textPrimary,
                  fontSize: AppTheme.fontSizeM,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
