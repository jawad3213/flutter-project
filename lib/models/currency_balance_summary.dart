import 'app_database.dart';

class CurrencyBalanceSummary {
  const CurrencyBalanceSummary._(this.totals);

  factory CurrencyBalanceSummary.fromAccounts(Iterable<Account> accounts) {
    final Map<String, double> totals = <String, double>{};
    for (final Account account in accounts) {
      totals.update(
        account.currencyCode,
        (double balance) => balance + account.balance,
        ifAbsent: () => account.balance,
      );
    }
    return CurrencyBalanceSummary._(Map<String, double>.unmodifiable(totals));
  }

  final Map<String, double> totals;

  bool get isEmpty => totals.isEmpty;
  bool get hasMultipleCurrencies => totals.length > 1;

  List<String> get formattedTotals {
    final List<MapEntry<String, double>> entries = totals.entries.toList()
      ..sort(
        (MapEntry<String, double> a, MapEntry<String, double> b) =>
            a.key.compareTo(b.key),
      );
    return entries
        .map(
          (MapEntry<String, double> entry) =>
              '${entry.value.toStringAsFixed(2)} ${entry.key}',
        )
        .toList(growable: false);
  }

  String get compactLabel {
    if (isEmpty) {
      return '0.00 MAD';
    }
    return formattedTotals.join(' · ');
  }
}
