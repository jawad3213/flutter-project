import '../../models/app_database.dart';
import '../../services/local/local_database_service.dart';
import '../../services/supabase/supabase_data_service.dart';

class TransferRepository {
  const TransferRepository({
    required this.localDatabaseService,
    required this.dataService,
  });

  final LocalDatabaseService localDatabaseService;
  final SupabaseDataService dataService;

  // ── Queries ───────────────────────────────────────────────────────────

  Stream<List<Transfer>> watchTransfers(String userId) {
    return localDatabaseService.watchTransfers(userId);
  }

  // ── Mutations ─────────────────────────────────────────────────────────

  Future<void> createTransfer({
    required String userId,
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  }) {
    return localDatabaseService.createTransfer(
      userId: userId,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      transferDate: transferDate,
      note: note,
    );
  }

  Future<void> deleteTransfer(String id) {
    return localDatabaseService.deleteTransfer(id);
  }
}
