import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseDataService {
  SupabaseDataService(this._client);

  final SupabaseClient _client;

  SupabaseClient get client => _client;

  Future<bool> isReachable() async {
    try {
      await _client
          .from('profiles')
          .select('id')
          .limit(1)
          .timeout(const Duration(seconds: 8));
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Profiles ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    return _client.from('profiles').select().eq('id', userId).maybeSingle();
  }

  Future<void> upsertProfile(
    String userId,
    Map<String, dynamic> payload,
  ) async {
    await _client.from('profiles').upsert(payload);
  }

  // ── Accounts ──────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchAccounts(String userId) async {
    return _client.from('accounts').select().eq('user_id', userId);
  }

  Future<void> upsertAccounts(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) {
      return;
    }
    await _client.from('accounts').upsert(rows);
  }

  Future<void> deleteAccountRemote(String id) async {
    await _client
        .from('accounts')
        .update(<String, dynamic>{
          'deleted_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  // ── Categories ────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchCategories(String userId) async {
    return _client.from('categories').select().eq('user_id', userId);
  }

  Future<void> upsertCategories(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) {
      return;
    }
    await _client.from('categories').upsert(rows);
  }

  Future<void> deleteCategoryRemote(String id) async {
    await _client
        .from('categories')
        .update(<String, dynamic>{
          'deleted_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  // ── Financial Entries ─────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchEntries(String userId) async {
    return _client.from('financial_entries').select().eq('user_id', userId);
  }

  Future<void> upsertEntries(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) {
      return;
    }
    await _client.from('financial_entries').upsert(rows);
  }

  Future<void> deleteEntryRemote(String id) async {
    await _client
        .from('financial_entries')
        .update(<String, dynamic>{
          'deleted_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  // ── Reminders ─────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchReminders(String userId) async {
    return _client.from('reminders').select().eq('user_id', userId);
  }

  Future<void> upsertReminders(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) {
      return;
    }
    await _client.from('reminders').upsert(rows);
  }

  Future<void> deleteReminderRemote(String id) async {
    await _client
        .from('reminders')
        .update(<String, dynamic>{
          'deleted_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  // ── Transfers ─────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchTransfers(String userId) async {
    return _client.from('transfers').select().eq('user_id', userId);
  }

  Future<void> upsertTransfers(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) {
      return;
    }
    await _client.from('transfers').upsert(rows);
  }

  Future<void> deleteTransferRemote(String id) async {
    await _client
        .from('transfers')
        .update(<String, dynamic>{
          'deleted_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }
}
