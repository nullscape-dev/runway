import 'package:flutter/material.dart';
import 'package:runway/components/content_sheet.dart';
import 'package:runway/components/runway_drawer.dart';
import 'package:runway/components/runway_scaffold.dart';
import 'package:runway/models/supa.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_colors_dark.dart';
import 'package:runway/style/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Successfully signed up!')));
      }
    } on AuthApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.message,
              style: TextStyle(color: AppColorsDark.textPrimary),
            ),
            backgroundColor: AppColors.negative,
          ),
        );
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Successfully signed in!')));
      }
    } on AuthApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.message,
              style: TextStyle(color: AppColorsDark.textPrimary),
            ),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signout() async {
    setState(() => _isLoading = true);

    try {
      await Supa.client.auth.signOut();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Signed out')));
      }
    } on AuthApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.message,
              style: TextStyle(color: AppColorsDark.textPrimary),
            ),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RunwayScaffold(
      view: RunwayView.premium,
      navigationButton: NavigationButton.back,
      title: 'Sign In',
      background: AppColors.positive,
      body: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingS),
        child: ContentSheet(
          child: Padding(
            padding: EdgeInsets.all(AppTheme.spacingL),
            child: Supa.isAuthenticated
                ? _buildUserInfo()
                : _buildAuthenticator(),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthenticator() {
    return Form(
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
                'Don\'t have an account? Sign up.',
                style: TextStyle(
                  fontSize: AppTheme.fontSizeL,
                  color: AppColors.of(context).textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SINGED IN AS',
          style: TextStyle(
            fontSize: AppTheme.fontSizeL,
            fontWeight: AppTheme.fontWeightMedium,
            letterSpacing: 1.5,
            color: AppColors.positive,
          ),
        ),
        Text(Supa.user!.email!, style: TextStyle(fontSize: AppTheme.fontSizeM)),
        Spacer(),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _signout,
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all<Color>(
                AppColors.positive,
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
    );
  }
}
