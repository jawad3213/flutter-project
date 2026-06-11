import 'package:flutter/material.dart';

import '../../core/design_system/app_design_system.dart';
import '../../core/design_system/app_dialog.dart';
import '../../models/app_database.dart' as db;

class AccountSelectorDialog extends StatefulWidget {
  const AccountSelectorDialog({
    super.key,
    required this.accounts,
    required this.selectedAccountId,
  });

  final List<db.Account> accounts;
  final String? selectedAccountId;

  @override
  State<AccountSelectorDialog> createState() => _AccountSelectorDialogState();
}

class _AccountSelectorDialogState extends State<AccountSelectorDialog> {
  String? _currentSelection;
  bool _hideBalance = false;

  @override
  void initState() {
    super.initState();
    _currentSelection = widget.selectedAccountId;
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: 'Sélectionner un compte',
      headerExtra: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              "Masquer le solde sur l'écran d'accueil",
              style: AppTextStyles.body.copyWith(
                color: const Color(0xFFE5E7EB), // gray-200
                fontSize: 15,
              ),
            ),
          ),
          Switch(
            value: _hideBalance,
            onChanged: (bool value) {
              setState(() => _hideBalance = value);
            },
            activeColor: const Color(0xFF3DBE8A),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey.shade500,
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: widget.accounts.map((db.Account account) {
          final bool isSelected = _currentSelection == account.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () {
                setState(() => _currentSelection = account.id);
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Custom Radio
                  Container(
                    margin: const EdgeInsets.only(top: 10, right: 16),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? const Color(0xFF3DBE8A) : const Color(0xFFA3A3A3),
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF3DBE8A),
                              ),
                            ),
                          )
                        : null,
                  ),
                  // Icon
                  Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: account.isPrimary ? const Color(0xFF5E8E7D) : const Color(0xFF8CA49A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  // Texts
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          account.name,
                          style: AppTextStyles.body.copyWith(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${account.balance.toStringAsFixed(2)} ${account.currencyCode}',
                          style: AppTextStyles.body.copyWith(
                            color: const Color(0xFFA3A3A3),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      actions: <Widget>[
        AppDialogAction(
          label: 'Annuler',
          onPressed: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 8),
        AppDialogAction(
          label: 'Sélectionner',
          onPressed: () => Navigator.of(context).pop(_currentSelection),
        ),
      ],
    );
  }
}
