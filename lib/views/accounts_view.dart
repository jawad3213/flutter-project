import 'package:flutter/material.dart';

import '../controllers/account_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../models/app_database.dart';
import '../models/currency_balance_summary.dart';
import 'widgets/app_drawer.dart';
import 'widgets/async_error_view.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';

class AccountsView extends StatefulWidget {
  const AccountsView({super.key});

  @override
  State<AccountsView> createState() => _AccountsViewState();
}

class _AccountsViewState extends State<AccountsView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final AccountController controller = AppScope.of(context).accountController;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) => Scaffold(
        key: _scaffoldKey,
        drawer: const AppDrawer(selectedItem: 'Comptes'),
        backgroundColor: AppColors.background,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: FloatingActionButton(
          onPressed: controller.isLoading
              ? null
              : () => Navigator.of(context).pushNamed('/add-account'),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          child: controller.isLoading
              ? const CircularProgressIndicator(strokeWidth: 2)
              : const Icon(Icons.add_rounded, size: 34),
        ),
        body: Column(
          children: <Widget>[
            RoundedTopHeader(
              title: 'Comptes',
              backgroundColor: AppColors.surfaceHeader,
              leading: AppMenuButton(
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                color: Colors.white,
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Account>>(
                stream: controller.watchAccounts(),
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<Account>> snapshot,
                    ) {
                      if (snapshot.hasError) {
                        return const AsyncErrorView(
                          message: 'Impossible de charger les comptes.',
                        );
                      }
                      final List<Account> accounts =
                          snapshot.data ?? const <Account>[];
                      final CurrencyBalanceSummary summary =
                          CurrencyBalanceSummary.fromAccounts(accounts);

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xl,
                          AppSpacing.md,
                          120,
                        ),
                        children: <Widget>[
                          Text(
                            'Total',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.xs,
                            children:
                                (summary.isEmpty
                                        ? <String>[summary.compactLabel]
                                        : summary.formattedTotals)
                                    .map(
                                      (String total) => Text(
                                        total,
                                        style: AppTextStyles.display.copyWith(
                                          color: AppColors.textPrimary,
                                          fontSize: 34,
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),
                          const SizedBox(height: 36),
                          if (snapshot.connectionState ==
                              ConnectionState.waiting)
                            const Center(child: CircularProgressIndicator())
                          else if (accounts.isEmpty)
                            const _EmptyAccounts()
                          else
                            ...accounts.map(
                              (Account account) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: _AccountCard(
                                  account: account,
                                  onDelete: account.isPrimary
                                      ? null
                                      : () => controller.deleteAccount(
                                          account.id,
                                        ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyAccounts extends StatelessWidget {
  const _EmptyAccounts();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 56,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Aucun compte pour le moment',
            style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account, required this.onDelete});

  final Account account;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              color: Color(0xFFA6CDA3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: Color(0xFF1F361F),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  account.name,
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (account.isPrimary)
                  Text(
                    'Compte principal',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '${account.balance.toStringAsFixed(2)} ${account.currencyCode}',
            style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
          ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
    );
  }
}
