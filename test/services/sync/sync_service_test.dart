import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter_project/models/app_database.dart';
import 'package:flutter_project/services/connectivity/connectivity_service.dart';
import 'package:flutter_project/services/supabase/supabase_auth_service.dart';
import 'package:flutter_project/services/supabase/supabase_data_service.dart';
import 'package:flutter_project/services/sync/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('overlapping sync requests wait for the active sync', () async {
    final AppDatabase database = AppDatabase(NativeDatabase.memory());
    final _FakeDataService dataService = _FakeDataService();
    final SyncService service = SyncService(
      database: database,
      authService: _FakeAuthService(),
      dataService: dataService,
      connectivityService: _OnlineConnectivityService(),
    );

    final Future<void> first = service.syncNow();
    await dataService.reachabilityStarted.future;

    bool secondCompleted = false;
    final Future<void> second = service.syncNow().then((_) {
      secondCompleted = true;
    });
    await Future<void>.delayed(Duration.zero);

    expect(secondCompleted, isFalse);
    expect(dataService.reachabilityChecks, 1);

    dataService.allowReachability.complete();
    await Future.wait(<Future<void>>[first, second]);

    expect(secondCompleted, isTrue);
    expect(dataService.reachabilityChecks, 1);
    await database.close();
  });
}

class _FakeAuthService extends SupabaseAuthService {
  _FakeAuthService()
    : super(SupabaseClient('https://example.supabase.co', 'test-key'));

  @override
  String? get currentUserId => 'user-1';
}

class _OnlineConnectivityService extends ConnectivityService {
  _OnlineConnectivityService() : super(Connectivity());

  @override
  Future<bool> isOnline() async => true;
}

class _FakeDataService extends SupabaseDataService {
  _FakeDataService()
    : super(SupabaseClient('https://example.supabase.co', 'test-key'));

  final Completer<void> reachabilityStarted = Completer<void>();
  final Completer<void> allowReachability = Completer<void>();
  int reachabilityChecks = 0;

  @override
  Future<bool> isReachable() async {
    reachabilityChecks++;
    reachabilityStarted.complete();
    await allowReachability.future;
    return true;
  }

  @override
  Future<Map<String, dynamic>?> fetchProfile(String userId) async => null;

  @override
  Future<List<Map<String, dynamic>>> fetchAccounts(String userId) async => [];

  @override
  Future<List<Map<String, dynamic>>> fetchCategories(String userId) async => [];

  @override
  Future<List<Map<String, dynamic>>> fetchEntries(String userId) async => [];

  @override
  Future<List<Map<String, dynamic>>> fetchReminders(String userId) async => [];

  @override
  Future<List<Map<String, dynamic>>> fetchTransfers(String userId) async => [];
}
