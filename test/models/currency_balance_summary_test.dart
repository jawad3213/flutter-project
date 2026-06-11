import 'package:flutter_project/models/app_database.dart';
import 'package:flutter_project/models/currency_balance_summary.dart';
import 'package:flutter_project/models/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('groups balances by currency instead of mixing amounts', () {
    final DateTime now = DateTime(2026, 6, 6);
    final CurrencyBalanceSummary summary =
        CurrencyBalanceSummary.fromAccounts(<Account>[
          Account(
            id: 'mad-1',
            userId: 'user-1',
            name: 'MAD',
            balance: 5000,
            currencyCode: 'MAD',
            isPrimary: true,
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
          ),
          Account(
            id: 'mad-2',
            userId: 'user-1',
            name: 'MAD 2',
            balance: 250,
            currencyCode: 'MAD',
            isPrimary: false,
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
          ),
          Account(
            id: 'eur-1',
            userId: 'user-1',
            name: 'EUR',
            balance: 100,
            currencyCode: 'EUR',
            isPrimary: false,
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
          ),
        ]);

    expect(summary.totals, <String, double>{'MAD': 5250, 'EUR': 100});
    expect(summary.compactLabel, '100.00 EUR · 5250.00 MAD');
    expect(summary.hasMultipleCurrencies, isTrue);
  });
}
