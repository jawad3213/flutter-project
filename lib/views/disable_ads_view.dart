import 'package:flutter/material.dart';

import '../core/design_system/app_design_system.dart';

class DisableAdsView extends StatefulWidget {
  const DisableAdsView({super.key});

  @override
  State<DisableAdsView> createState() => _DisableAdsViewState();
}

class _DisableAdsViewState extends State<DisableAdsView> {
  String _selectedPlan = 'year';

  void _showStoreUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Les achats integres necessitent la configuration du store.",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B110E),
      body: Stack(
        children: <Widget>[
          const _BackgroundContext(),
          Container(color: Colors.black.withValues(alpha: 0.62)),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - (AppSpacing.md * 2),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF242A1B),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(20),
                            ),
                            border: Border.all(color: const Color(0xFF2C3523)),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x55000000),
                                blurRadius: 28,
                                offset: Offset(0, 16),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      'Desactiver les annonces',
                                      style: AppTextStyles.headline.copyWith(
                                        color: const Color(0xFFE2E8F0),
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                "Nous prefererions ne pas le faire, mais nous avons du ajouter des publicites pour pouvoir maintenir et ameliorer notre application et maintenir sa gratuite.\n\nMais les publicites peuvent etre desactivees:",
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.84),
                                  height: 1.55,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              _PlanCard(
                                title: '1 annee',
                                subtitle: 'Economiser 58%',
                                price: '90,99 MAD',
                                priceSubtext: '7,48 / mois',
                                selected: _selectedPlan == 'year',
                                showRibbon: true,
                                onTap: () {
                                  setState(() {
                                    _selectedPlan = 'year';
                                  });
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _PlanCard(
                                title: '1 mois',
                                price: '17,99 MAD',
                                priceSubtext: '17,99 / mois',
                                selected: _selectedPlan == 'month',
                                onTap: () {
                                  setState(() {
                                    _selectedPlan = 'month';
                                  });
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _DividerOr(),
                              const SizedBox(height: AppSpacing.md),
                              _PlanCard(
                                title: 'Pour toujours',
                                price: '519,99 MAD',
                                selected: _selectedPlan == 'forever',
                                onTap: () {
                                  setState(() {
                                    _selectedPlan = 'forever';
                                  });
                                },
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: _showStoreUnavailable,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFC107),
                                    foregroundColor: const Color(0xFF5A4200),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                  child: Text(
                                    'Desactiver les annonces',
                                    style: AppTextStyles.body.copyWith(
                                      color: const Color(0xFF5A4200),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Center(
                                child: TextButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'La politique de confidentialite '
                                          "n'est pas encore configuree.",
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Politique de confidentialite',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.grey.shade400,
                                      decoration: TextDecoration.underline,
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
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.priceSubtext,
    this.showRibbon = false,
  });

  final String title;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final String? subtitle;
  final String? priceSubtext;
  final bool showRibbon;

  @override
  Widget build(BuildContext context) {
    final BoxDecoration decoration = selected
        ? const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[Color(0xFF00C689), Color(0xFF00A86B)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.all(Radius.circular(14)),
          )
        : BoxDecoration(
            color: Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            border: Border.all(color: const Color(0xFF1F4D36)),
          );

    final Color titleColor = selected ? Colors.white : const Color(0xFFE2E8F0);
    final Color subtitleColor = selected
        ? const Color(0xFFFFF1B8)
        : Colors.grey.shade400;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: Ink(
          decoration: decoration,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            style: AppTextStyles.headline.copyWith(
                              color: titleColor,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitle case final String value) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              value,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: subtitleColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          price,
                          style: AppTextStyles.headline.copyWith(
                            color: titleColor,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (priceSubtext case final String value) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            value,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: selected
                                  ? const Color(0xFFE8FFF7)
                                  : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (showRibbon)
                Positioned(
                  top: 0,
                  right: 0,
                  child: ClipPath(
                    clipper: _CornerRibbonClipper(),
                    child: Container(
                      width: 42,
                      height: 42,
                      color: const Color(0xFFFFC107),
                      alignment: const Alignment(0.42, -0.2),
                      child: Text(
                        '%',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: const Color(0xFF121C17),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DividerOr extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Container(height: 1, color: const Color(0xFF1F4D36)),
        Container(
          color: const Color(0xFF242A1B),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OU',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }
}

class _BackgroundContext extends StatelessWidget {
  const _BackgroundContext();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 86,
          color: const Color(0xFF1A231E),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 80),
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFF3A2828),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  'O',
                  style: TextStyle(
                    color: Color(0xFF8B6565),
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ...List<Widget>.generate(4, (int index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 26),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade600, width: 2),
                      borderRadius: BorderRadius.circular(index == 0 ? 12 : 6),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 88, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Apercu du compte',
                  style: AppTextStyles.headline.copyWith(
                    color: const Color(0xFF748C82),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Vos finances restent visibles ici',
                  style: AppTextStyles.body.copyWith(
                    color: const Color(0xFF748C82),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerRibbonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
