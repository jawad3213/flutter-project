import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/app_database.dart';
import '../../models/sync_status.dart';
import '../../core/utils/money_math.dart';
import '../connectivity/connectivity_service.dart';
import '../supabase/supabase_auth_service.dart';
import '../supabase/supabase_data_service.dart';

class SyncService {
  SyncService({
    required this.database,
    required this.authService,
    required this.dataService,
    required this.connectivityService,
  });

  final AppDatabase database;
  final SupabaseAuthService authService;
  final SupabaseDataService dataService;
  final ConnectivityService connectivityService;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<AuthState>? _authSubscription;
  Timer? _periodicTimer;
  Future<void>? _activeSync;
  Object? _lastError;

  Object? get lastError => _lastError;

  void startAutoSync() {
    _connectivitySubscription ??= connectivityService
        .watchConnectivity()
        .listen((List<ConnectivityResult> results) {
          if (results.any((ConnectivityResult result) {
            return result != ConnectivityResult.none;
          })) {
            _scheduleSync();
          }
        });
    _authSubscription ??= authService.authStateChanges.listen((_) {
      if (authService.currentUserId == null) {
        _periodicTimer?.cancel();
        _periodicTimer = null;
        return;
      }
      _startPeriodicSync();
      _scheduleSync();
    });
    if (authService.currentUserId != null) {
      _startPeriodicSync();
    }
  }

  void _startPeriodicSync() {
    _periodicTimer ??= Timer.periodic(
      const Duration(minutes: 15),
      (_) => _scheduleSync(),
    );
  }

  void _scheduleSync() {
    unawaited(
      syncNow().catchError((Object error, StackTrace stackTrace) {
        _lastError = error;
      }),
    );
  }

  Future<void> dispose() async {
    _periodicTimer?.cancel();
    await _connectivitySubscription?.cancel();
    await _authSubscription?.cancel();
  }

  Future<void> syncNow() {
    final Future<void>? activeSync = _activeSync;
    if (activeSync != null) {
      return activeSync;
    }

    late final Future<void> operation;
    operation = _performSync().whenComplete(() {
      if (identical(_activeSync, operation)) {
        _activeSync = null;
      }
    });
    _activeSync = operation;
    return operation;
  }

  Future<void> _performSync() async {
    final bool online = await connectivityService.isOnline();
    final String? userId = authService.currentUserId;
    if (!online || userId == null) {
      return;
    }
    if (!await dataService.isReachable()) {
      throw StateError('Le service distant est inaccessible.');
    }

    _lastError = null;
    await _pushAccounts(userId);
    await _pushCategories(userId);
    await _pushProfiles(userId);
    await _pushEntries(userId);
    await _pushReminders(userId);
    await _pushTransfers(userId);

    await _pullProfile(userId);
    await _pullAccounts(userId);
    await _pullCategories(userId);
    await _pullEntries(userId);
    await _pullReminders(userId);
    await _pullTransfers(userId);
  }

  Future<void> _pushProfiles(String userId) async {
    final List<Profile> rows = await database.getUnsyncedProfiles(userId);
    for (final Profile row in rows) {
      final Map<String, dynamic> payload = <String, dynamic>{
        'id': row.id,
        'preferred_currency_code': row.preferredCurrencyCode,
        'onboarding_completed': row.onboardingCompleted,
        'updated_at': row.updatedAt.toIso8601String(),
      };
      if (row.fullName != null) {
        payload['full_name'] = row.fullName;
      }
      await dataService.upsertProfile(row.id, payload);
    }
    if (rows.isNotEmpty) {
      await database.markProfilesSynced(
        rows.map((Profile row) => row.id).toList(),
      );
    }
  }

  Future<void> _pushAccounts(String userId) async {
    final List<Account> rows = await database.getUnsyncedAccounts(userId);
    final List<Account> active = rows
        .where((Account row) => row.syncStatus != SyncStatus.toDelete)
        .toList();
    await dataService.upsertAccounts(
      active
          .map(
            (Account row) => <String, dynamic>{
              'id': row.id,
              'user_id': row.userId,
              'name': row.name,
              'balance': row.balance,
              'currency_code': row.currencyCode,
              'is_primary': row.isPrimary,
              'created_at': row.createdAt.toIso8601String(),
              'updated_at': row.updatedAt.toIso8601String(),
              'deleted_at': row.deletedAt?.toIso8601String(),
            },
          )
          .toList(),
    );
    for (final Account row in rows.where(
      (Account row) => row.syncStatus == SyncStatus.toDelete,
    )) {
      await dataService.deleteAccountRemote(row.id);
    }
    if (rows.isNotEmpty) {
      await database.markAccountsSynced(
        rows.map((Account row) => row.id).toList(),
      );
    }
  }

  Future<void> _pushCategories(String userId) async {
    final List<Category> rows = await database.getUnsyncedCategories(userId);
    await dataService.upsertCategories(
      rows
          .where((Category row) => row.syncStatus != SyncStatus.toDelete)
          .map(
            (Category row) => <String, dynamic>{
              'id': row.id,
              'user_id': row.userId,
              'name': row.name,
              'entry_type': row.entryType,
              'icon_name': row.iconName,
              'color_hex': row.colorHex,
              'planned_amount': row.plannedAmount,
              'created_at': row.createdAt.toIso8601String(),
              'updated_at': row.updatedAt.toIso8601String(),
              'deleted_at': row.deletedAt?.toIso8601String(),
            },
          )
          .toList(),
    );
    for (final Category row in rows.where(
      (Category row) => row.syncStatus == SyncStatus.toDelete,
    )) {
      await dataService.deleteCategoryRemote(row.id);
    }
    if (rows.isNotEmpty) {
      await database.markCategoriesSynced(
        rows.map((Category row) => row.id).toList(),
      );
    }
  }

  Future<void> _pushEntries(String userId) async {
    final List<FinancialEntry> rows = await database.getUnsyncedEntries(userId);
    await dataService.upsertEntries(
      rows
          .where((FinancialEntry row) => row.syncStatus != SyncStatus.toDelete)
          .map(
            (FinancialEntry row) => <String, dynamic>{
              'id': row.id,
              'user_id': row.userId,
              'account_id': row.accountId,
              'category_id': row.categoryId,
              'entry_type': row.entryType,
              'amount': row.amount,
              'note': row.note,
              'entry_date': row.entryDate.toIso8601String(),
              'created_at': row.createdAt.toIso8601String(),
              'updated_at': row.updatedAt.toIso8601String(),
              'deleted_at': row.deletedAt?.toIso8601String(),
            },
          )
          .toList(),
    );
    for (final FinancialEntry row in rows.where(
      (FinancialEntry row) => row.syncStatus == SyncStatus.toDelete,
    )) {
      await dataService.deleteEntryRemote(row.id);
    }
    if (rows.isNotEmpty) {
      await database.markEntriesSynced(
        rows.map((FinancialEntry row) => row.id).toList(),
      );
    }
  }

  Future<void> _pushReminders(String userId) async {
    final List<Reminder> rows = await database.getUnsyncedReminders(userId);
    await dataService.upsertReminders(
      rows
          .where((Reminder row) => row.syncStatus != SyncStatus.toDelete)
          .map(
            (Reminder row) => <String, dynamic>{
              'id': row.id,
              'user_id': row.userId,
              'account_id': row.accountId,
              'category_id': row.categoryId,
              'title': row.title,
              'entry_type': row.entryType,
              'amount': row.amount,
              'frequency': row.frequency,
              'start_date': _dateOnly(row.startDate),
              'end_date': row.endDate == null ? null : _dateOnly(row.endDate!),
              'reminder_time': row.reminderTime,
              'auto_add': row.autoAdd,
              'created_at': row.createdAt.toIso8601String(),
              'updated_at': row.updatedAt.toIso8601String(),
              'deleted_at': row.deletedAt?.toIso8601String(),
            },
          )
          .toList(),
    );
    for (final Reminder row in rows.where(
      (Reminder row) => row.syncStatus == SyncStatus.toDelete,
    )) {
      await dataService.deleteReminderRemote(row.id);
    }
    if (rows.isNotEmpty) {
      await database.markRemindersSynced(
        rows.map((Reminder row) => row.id).toList(),
      );
    }
  }

  Future<void> _pushTransfers(String userId) async {
    final List<Transfer> rows = await database.getUnsyncedTransfers(userId);
    await dataService.upsertTransfers(
      rows
          .where((Transfer row) => row.syncStatus != SyncStatus.toDelete)
          .map(
            (Transfer row) => <String, dynamic>{
              'id': row.id,
              'user_id': row.userId,
              'from_account_id': row.fromAccountId,
              'to_account_id': row.toAccountId,
              'amount': row.amount,
              'note': row.note,
              'transfer_date': row.transferDate.toIso8601String(),
              'created_at': row.createdAt.toIso8601String(),
              'updated_at': row.updatedAt.toIso8601String(),
              'deleted_at': row.deletedAt?.toIso8601String(),
            },
          )
          .toList(),
    );
    for (final Transfer row in rows.where(
      (Transfer row) => row.syncStatus == SyncStatus.toDelete,
    )) {
      await dataService.deleteTransferRemote(row.id);
    }
    if (rows.isNotEmpty) {
      await database.markTransfersSynced(
        rows.map((Transfer row) => row.id).toList(),
      );
    }
  }

  Future<void> _pullAccounts(String userId) async {
    for (final Map<String, dynamic> row in await dataService.fetchAccounts(
      userId,
    )) {
      final DateTime remoteUpdatedAt = _date(row['updated_at']);
      final Account? local = await database.getAccountForSync(
        row['id'] as String,
      );
      if (!_shouldAcceptRemote(
        local?.syncStatus,
        local?.updatedAt,
        remoteUpdatedAt,
      )) {
        continue;
      }
      await database.upsertRemoteAccount(
        AccountsCompanion(
          id: Value(row['id'] as String),
          userId: Value(row['user_id'] as String),
          name: Value(row['name'] as String),
          balance: Value(_number(row['balance'])),
          currencyCode: Value(row['currency_code'] as String),
          isPrimary: Value(row['is_primary'] == true || row['is_primary'] == 1),
          createdAt: Value(_date(row['created_at'])),
          updatedAt: Value(remoteUpdatedAt),
          deletedAt: Value(_nullableDate(row['deleted_at'])),
          syncStatus: const Value(SyncStatus.synced),
          lastSyncedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> _pullProfile(String userId) async {
    final Map<String, dynamic>? row = await dataService.fetchProfile(userId);
    if (row == null) {
      return;
    }
    await database.upsertRemoteProfile(
      ProfilesCompanion(
        id: Value(row['id'] as String),
        fullName: Value(row['full_name'] as String?),
        preferredCurrencyCode: Value(row['preferred_currency_code'] as String?),
        onboardingCompleted: Value(
          row['onboarding_completed'] == true || row['onboarding_completed'] == 1,
        ),
        createdAt: Value(_date(row['created_at'])),
        updatedAt: Value(_date(row['updated_at'])),
        syncStatus: const Value(SyncStatus.synced),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _pullCategories(String userId) async {
    for (final Map<String, dynamic> row in await dataService.fetchCategories(
      userId,
    )) {
      final DateTime remoteUpdatedAt = _date(row['updated_at']);
      final Category? local = await database.getCategoryForSync(
        row['id'] as String,
      );
      if (!_shouldAcceptRemote(
        local?.syncStatus,
        local?.updatedAt,
        remoteUpdatedAt,
      )) {
        continue;
      }
      await database.upsertRemoteCategory(
        CategoriesCompanion(
          id: Value(row['id'] as String),
          userId: Value(row['user_id'] as String),
          name: Value(row['name'] as String),
          entryType: Value(row['entry_type'] as String),
          iconName: Value(row['icon_name'] as String?),
          colorHex: Value(row['color_hex'] as String?),
          plannedAmount: Value(_nullableNumber(row['planned_amount'])),
          createdAt: Value(_date(row['created_at'])),
          updatedAt: Value(remoteUpdatedAt),
          deletedAt: Value(_nullableDate(row['deleted_at'])),
          syncStatus: const Value(SyncStatus.synced),
          lastSyncedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> _pullEntries(String userId) async {
    for (final Map<String, dynamic> row in await dataService.fetchEntries(
      userId,
    )) {
      final DateTime remoteUpdatedAt = _date(row['updated_at']);
      final FinancialEntry? local = await database.getEntryForSync(
        row['id'] as String,
      );
      if (!_shouldAcceptRemote(
        local?.syncStatus,
        local?.updatedAt,
        remoteUpdatedAt,
      )) {
        continue;
      }
      await database.upsertRemoteEntry(
        FinancialEntriesCompanion(
          id: Value(row['id'] as String),
          userId: Value(row['user_id'] as String),
          accountId: Value(row['account_id'] as String),
          categoryId: Value(row['category_id'] as String?),
          entryType: Value(row['entry_type'] as String),
          amount: Value(_number(row['amount'])),
          note: Value(row['note'] as String?),
          entryDate: Value(_date(row['entry_date'])),
          createdAt: Value(_date(row['created_at'])),
          updatedAt: Value(remoteUpdatedAt),
          deletedAt: Value(_nullableDate(row['deleted_at'])),
          syncStatus: const Value(SyncStatus.synced),
          lastSyncedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> _pullReminders(String userId) async {
    for (final Map<String, dynamic> row in await dataService.fetchReminders(
      userId,
    )) {
      final DateTime remoteUpdatedAt = _date(row['updated_at']);
      final Reminder? local = await database.getReminderForSync(
        row['id'] as String,
      );
      if (!_shouldAcceptRemote(
        local?.syncStatus,
        local?.updatedAt,
        remoteUpdatedAt,
      )) {
        continue;
      }
      await database.upsertRemoteReminder(
        RemindersCompanion(
          id: Value(row['id'] as String),
          userId: Value(row['user_id'] as String),
          accountId: Value(row['account_id'] as String?),
          categoryId: Value(row['category_id'] as String?),
          title: Value(row['title'] as String),
          entryType: Value(row['entry_type'] as String),
          amount: Value(_nullableNumber(row['amount'])),
          frequency: Value(row['frequency'] as String),
          startDate: Value(_date(row['start_date'])),
          endDate: Value(_nullableDate(row['end_date'])),
          reminderTime: Value(row['reminder_time'] as String?),
          autoAdd: Value(row['auto_add'] == true || row['auto_add'] == 1),
          createdAt: Value(_date(row['created_at'])),
          updatedAt: Value(remoteUpdatedAt),
          deletedAt: Value(_nullableDate(row['deleted_at'])),
          syncStatus: const Value(SyncStatus.synced),
          lastSyncedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> _pullTransfers(String userId) async {
    for (final Map<String, dynamic> row in await dataService.fetchTransfers(
      userId,
    )) {
      final DateTime remoteUpdatedAt = _date(row['updated_at']);
      final Transfer? local = await database.getTransferForSync(
        row['id'] as String,
      );
      if (!_shouldAcceptRemote(
        local?.syncStatus,
        local?.updatedAt,
        remoteUpdatedAt,
      )) {
        continue;
      }
      await database.upsertRemoteTransfer(
        TransfersCompanion(
          id: Value(row['id'] as String),
          userId: Value(row['user_id'] as String),
          fromAccountId: Value(row['from_account_id'] as String),
          toAccountId: Value(row['to_account_id'] as String),
          amount: Value(_number(row['amount'])),
          note: Value(row['note'] as String?),
          transferDate: Value(_date(row['transfer_date'])),
          createdAt: Value(_date(row['created_at'])),
          updatedAt: Value(remoteUpdatedAt),
          deletedAt: Value(_nullableDate(row['deleted_at'])),
          syncStatus: const Value(SyncStatus.synced),
          lastSyncedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  static double _number(Object? value) => MoneyMath.normalize(
    value is num ? value.toDouble() : double.parse(value.toString()),
  );

  static double? _nullableNumber(Object? value) =>
      value == null ? null : _number(value);

  static DateTime _date(Object? value) =>
      DateTime.parse(value.toString()).toLocal();

  static DateTime? _nullableDate(Object? value) =>
      value == null ? null : _date(value);

  static String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static bool _shouldAcceptRemote(
    SyncStatus? localStatus,
    DateTime? localUpdatedAt,
    DateTime remoteUpdatedAt,
  ) {
    if (localStatus == null || localUpdatedAt == null) {
      return true;
    }
    return localStatus == SyncStatus.synced &&
        !remoteUpdatedAt.isBefore(localUpdatedAt);
  }
}
