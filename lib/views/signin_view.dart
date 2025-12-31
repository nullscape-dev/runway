import 'package:flutter/material.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/models/supa.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/utils/messages.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SigninView extends StatefulWidget {
  const SigninView({super.key});

  @override
  State<SigninView> createState() => _SigninViewState();
}

class _SigninViewState extends State<SigninView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Signs up through Supabase email and pops if successful.
  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await Supa.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (response.user != null && mounted) {
        Navigator.pop(context);
      }
    } on AuthApiException catch (e) {
      if (mounted) {
        Messages.error(context, e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await Supa.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (response.user != null && mounted) {
        Navigator.pop(context);
      }
    } on AuthApiException catch (e) {
      if (mounted) {
        Messages.error(context, e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RunwayScaffold(
      view: RunwayView.premium,
      navigationButton: NavigationButton.back,
      title: 'My Account',
      background: AppColors.positive,
      body: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingS),
        child: ContentSheet(
          child: Padding(
            padding: EdgeInsets.all(AppTheme.spacingL),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: _emailController,
                    decoration: AppTheme.buildInputDecoration(
                      context,
                      labelText: 'Email',
                      prefixIcon: Icon(
                        Icons.email,
                        color: AppColors.of(context).textSecondary,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!value.contains('@') || !value.contains('.')) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  TextFormField(
                    controller: _passwordController,
                    decoration: AppTheme.buildInputDecoration(
                      context,
                      labelText: 'Password',
                      prefixIcon: Icon(
                        Icons.lock,
                        color: AppColors.of(context).textSecondary,
                      ),
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 8) {
                        return 'Password must be at least 8 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingXL),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _signin,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all<Color>(
                          AppColors.positive,
                        ),
                      ),
                      child: const Text(
                        'Sign In',
                        style: TextStyle(
                          color: AppColorsDark.textPrimary,
                          fontSize: AppTheme.fontSizeM,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _isLoading ? null : _signup,
                      child: Text(
                        'Don\'t have an account?  Sign up instantly.',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeL,
                          color: AppColors.of(context).textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
