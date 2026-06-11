import 'package:flutter/material.dart';

import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import 'widgets/onboarding_stepper.dart';

class CurrencySetupView extends StatefulWidget {
  const CurrencySetupView({super.key});

  @override
  State<CurrencySetupView> createState() => _CurrencySetupViewState();
}

class _CurrencySetupViewState extends State<CurrencySetupView> {
  static const List<_CurrencyOption> _currencies = [
    _CurrencyOption(name: 'Dirham marocain', code: 'MAD'),
    _CurrencyOption(name: 'Euro', code: 'EUR'),
    _CurrencyOption(name: 'Dollar americain', code: 'USD'),
    _CurrencyOption(name: 'Peso argentin', code: 'ARS'),
    _CurrencyOption(name: 'Real bresilien', code: 'BRL'),
    _CurrencyOption(name: 'Peso mexicain', code: 'MXN'),
    _CurrencyOption(name: 'Afghani', code: 'AFN'),
    _CurrencyOption(name: 'Ariary malgache', code: 'MGA'),
    _CurrencyOption(name: 'Baht thailandais', code: 'THB'),
    _CurrencyOption(name: 'Binance Coin', code: 'BNB'),
    _CurrencyOption(name: 'Binance USD', code: 'BUSD'),
  ];

  String _query = '';
  String _selectedCode = 'MAD';
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    final onboarding = AppScope.of(context).onboardingController;
    onboarding.prepareForCurrentUser();
    _selectedCode = onboarding.currencyCode;
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final filteredCurrencies = _currencies.where((currency) {
      final normalizedQuery = _query.toLowerCase();
      return currency.name.toLowerCase().contains(normalizedQuery) ||
          currency.code.toLowerCase().contains(normalizedQuery);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceLow,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                12,
                AppSpacing.md,
                0,
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: OnboardingStepper(activeStep: 2),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 24),
                    child: Text(
                      'Choisissez votre devise par defaut',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  _CurrencySearchField(
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.only(bottom: 120),
                      itemCount: filteredCurrencies.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final currency = filteredCurrencies[index];
                        final isSelected = currency.code == _selectedCode;

                        return _CurrencyListTile(
                          currency: currency,
                          isSelected: isSelected,
                          onTap: () {
                            setState(() => _selectedCode = currency.code);
                            AppScope.of(
                              context,
                            ).onboardingController.setCurrency(currency.code);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: true,
                child: Container(
                  height: 120,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.surfaceLow,
                        AppColors.surfaceLow,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: 32,
              child: FilledButton(
                onPressed: () {
                  AppScope.of(
                    context,
                  ).onboardingController.setCurrency(_selectedCode);
                  Navigator.of(context).pushNamed('/primary-balance');
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                ),
                child: const Text('Suivant'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencySearchField extends StatelessWidget {
  const _CurrencySearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Rechercher',
        hintStyle: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        suffixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textMuted,
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.secondary),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
      ),
    );
  }
}

class _CurrencyListTile extends StatelessWidget {
  const _CurrencyListTile({
    required this.currency,
    required this.isSelected,
    required this.onTap,
  });

  final _CurrencyOption currency;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.surfaceHigh : Colors.transparent,
      borderRadius: AppRadii.large,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.large,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  currency.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                currency.code,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.check_circle,
                size: 20,
                color: isSelected ? AppColors.secondary : Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrencyOption {
  const _CurrencyOption({required this.name, required this.code});

  final String name;
  final String code;
}
