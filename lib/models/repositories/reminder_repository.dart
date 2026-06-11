import '../../models/app_database.dart';
import '../../services/local/local_database_service.dart';
import '../../services/supabase/supabase_data_service.dart';

class ReminderRepository {
  const ReminderRepository({
    required this.localDatabaseService,
    required this.dataService,
  });

  final LocalDatabaseService localDatabaseService;
  final SupabaseDataService dataService;

  // ── Queries ───────────────────────────────────────────────────────────

  Stream<List<Reminder>> watchReminders(String userId) {
    return localDatabaseService.watchReminders(userId);
  }

  // ── Mutations ─────────────────────────────────────────────────────────

  Future<void> createReminder({
    required String userId,
    required String title,
    required String entryType,
    required String frequency,
    required DateTime startDate,
    String? accountId,
    String? categoryId,
    double? amount,
    DateTime? endDate,
    String? reminderTime,
    bool autoAdd = false,
  }) {
    return localDatabaseService.createReminder(
      userId: userId,
      title: title,
      entryType: entryType,
      frequency: frequency,
      startDate: startDate,
      accountId: accountId,
      categoryId: categoryId,
      amount: amount,
      endDate: endDate,
      reminderTime: reminderTime,
      autoAdd: autoAdd,
    );
  }

  Future<void> deleteReminder(String id) {
    return localDatabaseService.deleteReminder(id);
  }
}
