import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';

class AuthLandingView extends StatelessWidget {
  const AuthLandingView({super.key});

  void _startSignupFlow(BuildContext context) {
    Navigator.of(context).pushNamed('/signup');
  }

  void _startLoginFlow(BuildContext context) {
    Navigator.of(context).pushNamed('/login');
  }

  Future<void> _signInWithGoogle(BuildContext context) async {
    final AuthController auth = AppScope.of(context).authController;
    await auth.signInWithGoogle();
    if (!context.mounted) {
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          const _BackgroundGlow(
            alignment: Alignment(0, -1.1),
            size: 260,
            color: Color(0x103DBE8A),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.lg,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - (AppSpacing.lg * 2),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceHigh.withValues(
                                  alpha: 0.88,
                                ),
                                borderRadius: AppRadii.pill,
                                border: Border.all(
                                  color: AppColors.outlineVariant.withValues(
                                    alpha: 0.24,
                                  ),
                                ),
                              ),
                              child: Text(
                                'Budget personnel',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textMint,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceHeader.withValues(
                                  alpha: 0.84,
                                ),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(28),
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.07),
                                ),
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_outlined,
                                color: AppColors.primary,
                                size: 38,
                              ),
                            ),
                            const SizedBox(height: 34),
                            Text(
                              'Prenez le controle de\nvotre budget',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.display.copyWith(
                                fontSize: 28,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Creez votre espace pour enregistrer vos depenses, suivre vos comptes et retrouver vos donnees a tout moment.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textMuted,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 40),
                            SizedBox(
                              width: 292,
                              height: 50,
                              child: FilledButton(
                                onPressed: () => _startSignupFlow(context),
                                child: Text(
                                  "S'inscrire",
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SizedBox(
                              width: 292,
                              height: 50,
                              child: OutlinedButton(
                                onPressed: () => _startLoginFlow(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textPrimary,
                                  side: BorderSide(
                                    color: AppColors.outline.withValues(
                                      alpha: 0.42,
                                    ),
                                  ),
                                  backgroundColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(18),
                                    ),
                                  ),
                                ),
                                child: Text(
                                  "S'identifier",
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            SizedBox(
                              width: 292,
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: AppColors.outlineVariant
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                    ),
                                    child: Text(
                                      'Ou continuer avec',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: AppColors.outlineVariant
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _GoogleButton(
                              onPressed: () => _signInWithGoogle(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 146,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.surfaceHigh.withValues(alpha: 0.82),
          side: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.28),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(18)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const _GoogleBadge(),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Google',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleBadge extends StatelessWidget {
  const _GoogleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        'G',
        style: AppTextStyles.bodySmall.copyWith(
          color: const Color(0xFFDB4437),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _BackgroundGlow extends StatelessWidget {
  const _BackgroundGlow({
    required this.alignment,
    required this.size,
    required this.color,
  });

  final Alignment alignment;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[color, Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }
}
