import 'package:flutter/material.dart';

import '../core/design_system/app_design_system.dart';

class BudgetWelcomeView extends StatelessWidget {
  const BudgetWelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundForest,
      body: Stack(
        children: [
          const _WelcomeGlow(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const _BudgetHeroIcon(),
                            const SizedBox(height: 50),
                            Text(
                              'Bienvenue dans Gestion de budget !',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: AppColors.textMint,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Gestion de budget - une application pour suivre facilement les revenus et les depenses',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: SizedBox(
                      width: 300,
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.of(context).pushReplacementNamed('/auth'),
                        style: FilledButton.styleFrom(
                          foregroundColor: AppColors.buttonDarkText,
                          textStyle: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 2),
                          child: Text('DEMARRER'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeGlow extends StatelessWidget {
  const _WelcomeGlow();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, -0.2),
      child: IgnorePointer(
        child: Container(
          width: 380,
          height: 380,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0x227DD8B3), Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }
}

class _BudgetHeroIcon extends StatelessWidget {
  const _BudgetHeroIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFFD56C), AppColors.primaryContainer],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66EBB035),
            blurRadius: 32,
            offset: Offset(0, 18),
          ),
        ],
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1.5,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.monetization_on_rounded,
          size: 68,
          color: AppColors.buttonDarkText,
        ),
      ),
    );
  }
}
