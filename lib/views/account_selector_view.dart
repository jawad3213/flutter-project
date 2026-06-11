import 'package:flutter/material.dart';

import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../models/app_database.dart';
import '../models/currency_balance_summary.dart';
import 'widgets/async_error_view.dart';

class AccountSelectorDialog extends StatefulWidget {
  const AccountSelectorDialog({super.key});

  @override
  State<AccountSelectorDialog> createState() => _AccountSelectorDialogState();
}

class _AccountSelectorDialogState extends State<AccountSelectorDialog> {
  String _selectedAccount = 'total';

  @override
  Widget build(BuildContext context) {
    final accountController = AppScope.of(context).accountController;
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: StreamBuilder<List<Account>>(
          stream: accountController.watchAccounts(),
          builder:
              (BuildContext context, AsyncSnapshot<List<Account>> snapshot) {
                if (snapshot.hasError) {
                  return const AsyncErrorView(
                    message: 'Impossible de charger les comptes.',
                  );
                }
                final List<Account> accounts =
                    snapshot.data ?? const <Account>[];
                final CurrencyBalanceSummary summary =
                    CurrencyBalanceSummary.fromAccounts(accounts);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Selectionner un compte',
                      style: AppTextStyles.headline,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    RadioGroup<String>(
                      groupValue: _selectedAccount,
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() => _selectedAccount = value);
                        }
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          RadioListTile<String>(
                            value: 'total',
                            title: const Text('Total'),
                            subtitle: Text(summary.compactLabel),
                          ),
                          ...accounts.map(
                            (Account account) => RadioListTile<String>(
                              value: account.id,
                              title: Text(account.name),
                              subtitle: Text(
                                '${account.balance.toStringAsFixed(2)} '
                                '${account.currencyCode}',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Annuler'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.of(context).pop(_selectedAccount),
                          child: const Text('Selectionner'),
                        ),
                      ],
                    ),
                  ],
                );
              },
        ),
      ),
    );
  }
}
