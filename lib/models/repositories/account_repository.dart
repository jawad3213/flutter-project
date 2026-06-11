import '../../models/app_database.dart';
import '../../services/local/local_database_service.dart';
import '../../services/supabase/supabase_data_service.dart';

class AccountRepository {
  const AccountRepository({
    required this.localDatabaseService,
    required this.dataService,
  });

  final LocalDatabaseService localDatabaseService;
  final SupabaseDataService dataService;

  // ── Queries ───────────────────────────────────────────────────────────

  Stream<List<Account>> watchAccounts(String userId) {
    return localDatabaseService.watchAccounts(userId);
  }

  Future<List<Account>> getAccounts(String userId) {
    return localDatabaseService.getAccounts(userId);
  }

  Future<Account?> getAccountById(String id) {
    return localDatabaseService.getAccountById(id);
  }

  Future<Account?> getPrimaryAccount(String userId) {
    return localDatabaseService.getPrimaryAccount(userId);
  }

  // ── Mutations ─────────────────────────────────────────────────────────

  Future<void> createAccount({
    required String userId,
    required String name,
    required String currencyCode,
    double balance = 0,
    bool isPrimary = false,
    String? id,
  }) {
    return localDatabaseService.createAccount(
      userId: userId,
      name: name,
      currencyCode: currencyCode,
      balance: balance,
      isPrimary: isPrimary,
      id: id,
    );
  }

  Future<void> updateAccount({
    required String id,
    String? name,
    double? balance,
    bool? isPrimary,
  }) {
    return localDatabaseService.updateAccount(
      id: id,
      name: name,
      balance: balance,
      isPrimary: isPrimary,
    );
  }

  Future<void> updateBalance({
    required String accountId,
    required double delta,
  }) async {
    final Account? account = await localDatabaseService.getAccountById(
      accountId,
    );
    if (account == null) {
      return;
    }
    return localDatabaseService.updateAccount(
      id: accountId,
      balance: account.balance + delta,
    );
  }

  Future<void> deleteAccount(String id) {
    return localDatabaseService.deleteAccount(id);
  }
}
