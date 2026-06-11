import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import 'widgets/auth_layout.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || !_acceptedTerms) {
      if (!_acceptedTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please accept the Terms of Use and Privacy Policy.'),
          ),
        );
      }
      return;
    }

    final AuthController auth = AppScope.of(context).authController;
    await auth.signUp(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }
    if (auth.errorMessage != null) {
      if (auth.errorCode == 'over_email_send_rate_limit') {
        _startCooldown();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(auth.errorMessage!)));
      return;
    }
    if (auth.emailConfirmationRequired) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Compte cree. Verifiez votre email, confirmez le compte, '
            'puis connectez-vous.',
          ),
        ),
      );
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }
    Navigator.of(context).pushReplacementNamed('/currency-setup');
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = 50);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted || _cooldownSeconds <= 1) {
        timer.cancel();
        if (mounted) {
          setState(() => _cooldownSeconds = 0);
        }
        return;
      }
      setState(() => _cooldownSeconds--);
    });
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
    final passwordStrength = _passwordStrength(_passwordController.text);

    final AuthController auth = AppScope.of(context).authController;

    return ListenableBuilder(
      listenable: auth,
      builder: (BuildContext context, Widget? child) => AuthPageScaffold(
        child: AuthCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(
                  icon: Icons.person_add_alt_1_rounded,
                  title: 'Create account',
                  subtitle: 'Start tracking your money in a few simple steps.',
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthTextField(
                  controller: _nameController,
                  label: 'Full name',
                  hintText: 'Your full name',
                  icon: Icons.person_rounded,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Enter your full name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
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
                  hintText: 'Create a password',
                  obscureText: _obscurePassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  validator: (value) {
                    if ((value ?? '').isEmpty) {
                      return 'Enter a password.';
                    }
                    if ((value ?? '').length < 6) {
                      return 'Password must be at least 6 characters.';
                    }
                    return null;
                  },
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.xs),
                _PasswordStrengthBar(strength: passwordStrength),
                const SizedBox(height: AppSpacing.md),
                AuthPasswordField(
                  controller: _confirmPasswordController,
                  label: 'Confirm password',
                  hintText: 'Repeat your password',
                  obscureText: _obscureConfirmPassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                  validator: (value) {
                    if ((value ?? '').isEmpty) {
                      return 'Confirm your password.';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      activeColor: AppColors.secondary,
                      checkColor: AppColors.onSecondaryContainer,
                      side: const BorderSide(
                        color: AppColors.textMuted,
                        width: 2,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _acceptedTerms = value ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  height: 1.45,
                                ),
                            children: const [
                              TextSpan(text: 'I agree to the '),
                              TextSpan(
                                text: 'Terms of Use',
                                style: TextStyle(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(text: ' and '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: auth.isLoading || _cooldownSeconds > 0
                      ? null
                      : _submit,
                  child: auth.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _cooldownSeconds > 0
                              ? 'Reessayer dans ${_cooldownSeconds}s'
                              : 'Create account',
                        ),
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
                  leadingText: 'Already have an account?',
                  actionText: 'Log in',
                  trailingText: '(c) 2024 Financial Nurturing',
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed('/login');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _PasswordStrength _passwordStrength(String password) {
    if (password.isEmpty) {
      return const _PasswordStrength(fraction: 0.0, label: 'Empty');
    }

    if (password.length < 6) {
      return const _PasswordStrength(fraction: 0.33, label: 'Weak');
    }

    if (password.length < 10) {
      return const _PasswordStrength(fraction: 0.66, label: 'Medium');
    }

    return const _PasswordStrength(fraction: 1.0, label: 'Strong');
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  const _PasswordStrengthBar({required this.strength});

  final _PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    Color color;
    if (strength.fraction >= 1.0) {
      color = AppColors.secondary;
    } else if (strength.fraction >= 0.66) {
      color = AppColors.primary;
    } else {
      color = const Color(0xFFB88A33);
    }

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: strength.fraction,
              backgroundColor: AppColors.surfaceHighest,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 52,
          child: Text(
            strength.label,
            textAlign: TextAlign.right,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

class _PasswordStrength {
  const _PasswordStrength({required this.fraction, required this.label});

  final double fraction;
  final String label;
}
