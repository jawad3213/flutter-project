import '../../models/app_database.dart';
import '../../models/transaction_photo_draft.dart';
import '../../services/local/local_database_service.dart';
import '../../services/supabase/supabase_data_service.dart';

class FinancialEntryRepository {
  const FinancialEntryRepository({
    required this.localDatabaseService,
    required this.dataService,
  });

  final LocalDatabaseService localDatabaseService;
  final SupabaseDataService dataService;

  // ── Queries ───────────────────────────────────────────────────────────

  Stream<List<FinancialEntry>> watchEntries(String userId, String entryType) {
    return localDatabaseService.watchEntries(userId, entryType);
  }

  Stream<List<FinancialEntry>> watchAllEntries(String userId) {
    return localDatabaseService.watchAllEntries(userId);
  }

  Stream<List<EntryTag>> watchTags(String userId) {
    return localDatabaseService.watchTags(userId);
  }

  Stream<List<EntryTag>> watchTagsForEntry(String entryId) {
    return localDatabaseService.watchTagsForEntry(entryId);
  }

  Stream<List<EntryAttachment>> watchAttachments(String entryId) {
    return localDatabaseService.watchAttachments(entryId);
  }

  Future<List<FinancialEntry>> getEntriesByDateRange(
    String userId,
    String entryType,
    DateTime start,
    DateTime end,
  ) {
    return localDatabaseService.getEntriesByDateRange(
      userId,
      entryType,
      start,
      end,
    );
  }

  Future<List<FinancialEntry>> getAllEntriesByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return localDatabaseService.getAllEntriesByDateRange(userId, start, end);
  }

  /// Returns the total amount of entries of a given type within a date range.
  Future<double> sumByType(
    String userId,
    String entryType,
    DateTime start,
    DateTime end,
  ) async {
    final List<FinancialEntry> entries = await getEntriesByDateRange(
      userId,
      entryType,
      start,
      end,
    );
    double total = 0;
    for (final FinancialEntry e in entries) {
      total += e.amount;
    }
    return total;
  }

  /// Groups entries by category and returns totals as a map.
  Future<Map<String?, double>> sumByCategory(
    String userId,
    String entryType,
    DateTime start,
    DateTime end,
  ) async {
    final List<FinancialEntry> entries = await getEntriesByDateRange(
      userId,
      entryType,
      start,
      end,
    );
    final Map<String?, double> totals = <String?, double>{};
    for (final FinancialEntry e in entries) {
      totals[e.categoryId] = (totals[e.categoryId] ?? 0) + e.amount;
    }
    return totals;
  }

  // ── Mutations ─────────────────────────────────────────────────────────

  Future<void> createEntry({
    required String userId,
    required String accountId,
    required String entryType,
    required double amount,
    required DateTime entryDate,
    String? categoryId,
    String? note,
    String? id,
  }) {
    return localDatabaseService.createEntry(
      userId: userId,
      accountId: accountId,
      entryType: entryType,
      amount: amount,
      entryDate: entryDate,
      categoryId: categoryId,
      note: note,
      id: id,
    );
  }

  Future<void> createEntryAndUpdateBalance({
    required String userId,
    required String accountId,
    required String entryType,
    required double amount,
    required DateTime entryDate,
    String? categoryId,
    String? note,
    String? id,
    Set<String> tagNames = const <String>{},
    List<TransactionPhotoDraft> photos = const <TransactionPhotoDraft>[],
  }) {
    return localDatabaseService.createEntryAndUpdateBalance(
      userId: userId,
      accountId: accountId,
      entryType: entryType,
      amount: amount,
      entryDate: entryDate,
      categoryId: categoryId,
      note: note,
      id: id,
      tagNames: tagNames,
      photos: photos,
    );
  }

  Future<void> updateEntry({
    required String id,
    double? amount,
    String? categoryId,
    String? note,
    DateTime? entryDate,
  }) {
    return localDatabaseService.updateEntry(
      id: id,
      amount: amount,
      categoryId: categoryId,
      note: note,
      entryDate: entryDate,
    );
  }

  Future<void> deleteEntry(String id) {
    return localDatabaseService.deleteEntry(id);
  }

  Future<void> deleteEntryAndRestoreBalance(String id) {
    return localDatabaseService.deleteEntryAndRestoreBalance(id);
  }
}
