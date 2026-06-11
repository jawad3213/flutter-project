import 'package:flutter/material.dart';

import '../../core/bootstrap/app_scope.dart';
import '../../core/design_system/app_design_system.dart';
import '../../models/app_database.dart';
import '../../models/currency_balance_summary.dart';
import 'app_menu_data.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.selectedItem});

  final String selectedItem;

  Future<void> _handleSelection(
    BuildContext context,
    AppMenuItemData item,
  ) async {
    Navigator.of(context).pop();

    if (item.routeName case final String routeName) {
      final String? currentRoute = ModalRoute.of(context)?.settings.name;
      if (currentRoute == routeName) {
        return;
      }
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
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.82,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(0, 12, 18, 12),
          decoration: BoxDecoration(
            color: const Color(0xFF2B4737),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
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
              const _MenuHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                  children: appMenuGroups.map((AppMenuGroup group) {
                    return _MenuGroupWidget(
                      group: group,
                      selectedItem: selectedItem,
                      onSelected: (item) => _handleSelection(context, item),
                    );
                  }).toList(),
                ),
              ),
              const _MenuFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader();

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFF46624E), Color(0xFF1D2B22)],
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
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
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
                              'Solde : ${summary.compactLabel}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: const Color(0xFFFFB300),
                                fontWeight: FontWeight.w700,
                              ),
                            );
                          },
                    ),
                  ],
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
            padding: const EdgeInsets.fromLTRB(10, 2, 10, AppSpacing.sm),
            child: Text(
              group.title,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary.withValues(alpha: 0.88),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
          ...group.items.map((item) {
            final bool isSelected = item.label == selectedItem;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Material(
                color: isSelected
                    ? const Color(0xFF0F8A6F)
                    : Colors.transparent,
                borderRadius: const BorderRadius.all(Radius.circular(999)),
                child: InkWell(
                  onTap: () => onSelected(item),
                  borderRadius: const BorderRadius.all(Radius.circular(999)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.14)
                                : const Color(0xFF355242),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(11),
                            ),
                          ),
                          child: Icon(
                            item.icon,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFFD5DAC8),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            item.label,
                            style: AppTextStyles.body.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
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
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Column(
        children: <Widget>[
          Container(height: 1, color: Colors.white.withValues(alpha: 0.06)),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.history_toggle_off_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                _formatNow(),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary.withValues(alpha: 0.82),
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
