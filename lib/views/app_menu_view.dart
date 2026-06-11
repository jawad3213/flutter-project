import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../models/app_database.dart';
import '../models/currency_balance_summary.dart';
import 'widgets/app_menu_data.dart';

class AppMenuView extends StatefulWidget {
  const AppMenuView({super.key});

  @override
  State<AppMenuView> createState() => _AppMenuViewState();
}

class _AppMenuViewState extends State<AppMenuView> {
  String _selectedItem = 'Accueil';

  Future<void> _handleSelection(AppMenuItemData item) async {
    setState(() {
      _selectedItem = item.label;
    });

    if (item.routeName case final String routeName) {
      Navigator.of(context).pushReplacementNamed(routeName);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.label} n\'a pas encore de page.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(color: Colors.black.withValues(alpha: 0.5)),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: const SizedBox.shrink(),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: SafeArea(
              child: Container(
                width: size.width * 0.82,
                constraints: const BoxConstraints(maxWidth: 372),
                margin: const EdgeInsets.fromLTRB(12, 12, 56, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF24382C),
                  borderRadius: const BorderRadius.all(Radius.circular(28)),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x44000000),
                      blurRadius: 32,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  children: <Widget>[
                    _MenuHeader(onClose: () => Navigator.of(context).pop()),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                        children: appMenuGroups.map((AppMenuGroup group) {
                          return _MenuGroupWidget(
                            group: group,
                            selectedItem: _selectedItem,
                            onSelected: _handleSelection,
                          );
                        }).toList(),
                      ),
                    ),
                    const _MenuFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final dependencies = AppScope.of(context);
    final String fullName =
        dependencies.authService.currentUser?.userMetadata?['full_name']
            as String? ??
        dependencies.authService.currentUser?.email ??
        'Utilisateur';

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFF45604D), Color(0xFF1C2A21)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.textPrimary,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      fullName,
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    StreamBuilder<List<Account>>(
                      stream: dependencies.accountController.watchAccounts(),
                      builder:
                          (
                            BuildContext context,
                            AsyncSnapshot<List<Account>> snapshot,
                          ) {
                            if (snapshot.hasError) {
                              return Text(
                                'Solde indisponible',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.redAccent,
                                ),
                              );
                            }
                            final List<Account> accounts =
                                snapshot.data ?? const <Account>[];
                            final CurrencyBalanceSummary summary =
                                CurrencyBalanceSummary.fromAccounts(accounts);
                            return Text(
                              'Solde total : ${summary.compactLabel}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.06)),
        ],
      ),
    );
  }
}

class _MenuGroupWidget extends StatelessWidget {
  const _MenuGroupWidget({
    required this.group,
    required this.selectedItem,
    required this.onSelected,
  });

  final AppMenuGroup group;
  final String selectedItem;
  final ValueChanged<AppMenuItemData> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, AppSpacing.sm),
            child: Text(
              group.title,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...group.items.map((item) {
            final bool isSelected = item.label == selectedItem;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Material(
                color: isSelected
                    ? const Color(0xFF0C7056)
                    : Colors.transparent,
                borderRadius: const BorderRadius.all(Radius.circular(18)),
                child: InkWell(
                  onTap: () => onSelected(item),
                  borderRadius: const BorderRadius.all(Radius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.12)
                                : const Color(0xFF2E4738),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                          ),
                          child: Icon(
                            item.icon,
                            color: isSelected
                                ? AppColors.onSecondaryContainer
                                : AppColors.textMuted,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            item.label,
                            style: AppTextStyles.body.copyWith(
                              color: isSelected
                                  ? AppColors.onSecondaryContainer
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: isSelected
                              ? AppColors.onSecondaryContainer
                              : AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MenuFooter extends StatelessWidget {
  const _MenuFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      child: Column(
        children: <Widget>[
          Container(height: 1, color: Colors.white.withValues(alpha: 0.06)),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                _formatNow(),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatNow() {
    final DateTime now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }
}
