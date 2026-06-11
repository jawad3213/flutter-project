import 'package:flutter/foundation.dart';

import '../services/local/local_database_service.dart';
import '../services/supabase/supabase_auth_service.dart';
import '../services/sync/sync_service.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({
    required SupabaseAuthService authService,
    required LocalDatabaseService localDatabaseService,
    required SyncService syncService,
  }) : _authService = authService,
       _localDatabaseService = localDatabaseService,
       _syncService = syncService;

  final SupabaseAuthService _authService;
  final LocalDatabaseService _localDatabaseService;
  final SyncService _syncService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<bool> syncNow() => _run(() => _syncService.syncNow());

  Future<bool> signOut() {
    return _run(() async {
      await _syncService.syncNow();
      await _authService.signOut();
      await _localDatabaseService.clearAllData();
    });
  }

  Future<bool> clearLocalData() {
    return _run(_localDatabaseService.clearAllData);
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (_) {
      _errorMessage =
          'L\'operation a echoue. Verifiez votre connexion et reessayez.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
