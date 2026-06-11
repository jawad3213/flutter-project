import 'package:flutter/material.dart';

import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../controllers/auth_controller.dart';
import 'widgets/auth_layout.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final AuthController auth = AppScope.of(context).authController;

    await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(
      auth.onboardingRequired ? '/currency-setup' : '/dashboard',
      (route) => false,
    );
  }

  Future<void> _resetPassword() async {
    final String email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email address first.')),
      );
      return;
    }

    final AuthController auth = AppScope.of(context).authController;
    await auth.resetPassword(email);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          auth.errorMessage ??
              'A password reset link has been sent to your email.',
        ),
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    final AuthController auth = AppScope.of(context).authController;
    await auth.signInWithGoogle();
    if (!mounted) {
      return;
    }
    if (auth.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(auth.errorMessage!)));
      return;
    }
    if (auth.isAuthenticated) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        auth.onboardingRequired ? '/currency-setup' : '/dashboard',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = AppScope.of(context).authController;

    return ListenableBuilder(
      listenable: auth,
      builder: (BuildContext context, Widget? child) {
        return AuthPageScaffold(
          child: AuthCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    icon: Icons.lock_outline_rounded,
                    title: 'Sign in',
                    subtitle: 'Welcome back. Continue where you left off.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AuthTextField(
                    controller: _emailController,
                    label: 'Email address',
                    hintText: 'hello@growth.com',
                    icon: Icons.mail_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return 'Enter your email address.';
                      }
                      if (!text.contains('@')) {
                        return 'Enter a valid email address.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthPasswordField(
                    controller: _passwordController,
                    label: 'Password',
                    hintText: 'Enter your password',
                    obscureText: _obscurePassword,
                    trailingLabel: 'Forgot password?',
                    onTrailingTap: auth.isLoading ? null : _resetPassword,
                    onToggleVisibility: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    validator: (value) {
                      if ((value ?? '').isEmpty) {
                        return 'Enter your password.';
                      }
                      if ((value ?? '').length < 6) {
                        return 'Password must be at least 6 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: auth.isLoading ? null : _submit,
                    child: auth.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Log in'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(
                        color: AppColors.surfaceHighest.withValues(alpha: 0.9),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.fingerprint_rounded),
                    label: const Text('Fingerprint unavailable'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const AuthDividerLabel(label: 'Or continue with'),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 160,
                        child: AuthSocialButton(
                          icon: Icons.account_circle_rounded,
                          label: 'Google',
                          onTap: auth.isLoading ? () {} : _signInWithGoogle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AuthFooterPrompt(
                    leadingText: 'New here?',
                    actionText: 'Create an account',
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/signup');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
