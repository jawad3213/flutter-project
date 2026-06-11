import 'package:flutter/material.dart';

import '../controllers/onboarding_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../models/onboarding_data.dart';
import 'widgets/onboarding_stepper.dart';

class PrimaryBalanceSetupView extends StatefulWidget {
  const PrimaryBalanceSetupView({super.key});

  @override
  State<PrimaryBalanceSetupView> createState() =>
      _PrimaryBalanceSetupViewState();
}

class _PrimaryBalanceSetupViewState extends State<PrimaryBalanceSetupView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _balanceController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final OnboardingController onboarding = AppScope.of(
      context,
    ).onboardingController;

    return ListenableBuilder(
      listenable: onboarding,
      builder: (BuildContext context, Widget? child) => Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            const _BalanceBackgroundDecor(),
            SafeArea(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.lg,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - AppSpacing.lg,
                      ),
                      child: IntrinsicHeight(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  onPressed: () {
                                    if (Navigator.of(context).canPop()) {
                                      Navigator.of(context).pop();
                                    } else {
                                      Navigator.of(
                                        context,
                                      ).pushReplacementNamed('/currency-setup');
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: AppColors.textPrimary,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              const OnboardingStepper(activeStep: 3),
                              const Spacer(),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 380,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'Saisir le solde\ndu compte principal',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge
                                          ?.copyWith(height: 1.18),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Vous pouvez ajouter des comptes dans la section Comptes',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.textMuted,
                                          ),
                                    ),
                                    const SizedBox(height: 48),
                                    _BalanceInputRow(
                                      controller: _balanceController,
                                      focusNode: _focusNode,
                                      currencyCode: onboarding.currencyCode,
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              const SizedBox(height: 48),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: onboarding.isLoading
                                      ? null
                                      : () => _completeOnboarding(onboarding),
                                  child: onboarding.isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text('Suivant'),
                                            SizedBox(width: 8),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                ),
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
      ),
    );
  }

  Future<void> _completeOnboarding(OnboardingController onboarding) async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final double balance = OnboardingData.parseBalance(
      _balanceController.text,
    )!;
    onboarding.setInitialBalance(balance);
    final bool completed = await onboarding.completeOnboarding();
    if (!mounted) {
      return;
    }
    if (!completed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            onboarding.errorMessage ??
                'Impossible de terminer la configuration.',
          ),
        ),
      );
      return;
    }

    final dependencies = AppScope.of(context);
    dependencies.authController.markOnboardingCompleted();
    dependencies.appBootstrapController.markOnboardingCompleted();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil('/dashboard', (route) => false);
    onboarding.reset();
  }
}

class _BalanceInputRow extends StatelessWidget {
  const _BalanceInputRow({
    required this.controller,
    required this.focusNode,
    required this.currencyCode,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 192,
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(color: AppColors.textPrimary),
            cursorColor: AppColors.secondary,
            decoration: InputDecoration(
              hintText: '0.00',
              hintStyle: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: AppColors.outlineVariant.withValues(alpha: 0.5),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.outlineVariant,
                  width: 2,
                ),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.secondary, width: 2),
              ),
              errorBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.redAccent, width: 2),
              ),
              focusedErrorBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.redAccent, width: 2),
              ),
            ),
            validator: (String? value) {
              if (OnboardingData.parseBalance(value ?? '') == null) {
                return 'Saisissez un solde valide.';
              }
              return null;
            },
            onChanged: (value) {
              final sanitized = _sanitizeValue(value);
              if (sanitized != value) {
                controller.value = TextEditingValue(
                  text: sanitized,
                  selection: TextSelection.collapsed(offset: sanitized.length),
                );
              }
            },
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            currencyCode,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: AppColors.secondary),
          ),
        ),
      ],
    );
  }

  String _sanitizeValue(String value) {
    final filtered = value.replaceAll(RegExp(r'[^0-9.,]'), '');
    final normalized = filtered.replaceAll(',', '.');
    final parts = normalized.split('.');
    if (parts.length <= 2) {
      return filtered;
    }
    return '${parts.first}.${parts.skip(1).join()}';
  }
}

class _BalanceBackgroundDecor extends StatelessWidget {
  const _BalanceBackgroundDecor();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: const [
          Positioned(
            top: -120,
            left: -120,
            child: _DecorGlow(size: 256, color: Color(0x332D4435)),
          ),
          Positioned(
            bottom: 180,
            right: -80,
            child: _DecorGlow(size: 192, color: Color(0x1A017455)),
          ),
        ],
      ),
    );
  }
}

class _DecorGlow extends StatelessWidget {
  const _DecorGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 72, spreadRadius: 16)],
      ),
    );
  }
}
