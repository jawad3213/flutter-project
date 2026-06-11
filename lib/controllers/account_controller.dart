import 'package:flutter/foundation.dart';

import '../models/app_database.dart';
import '../models/repositories/account_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

/// Manages the account list, creation, and updates.
class AccountController extends ChangeNotifier {
  AccountController({
    required SupabaseAuthService authService,
    required AccountRepository accountRepository,
  }) : _authService = authService,
       _accountRepository = accountRepository;

  final SupabaseAuthService _authService;
  final AccountRepository _accountRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Stream<List<Account>> watchAccounts() {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return const Stream<List<Account>>.empty();
    }
    return _accountRepository.watchAccounts(userId);
  }

  Future<Account?> getPrimaryAccount() {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return Future<Account?>.value();
    }
    return _accountRepository.getPrimaryAccount(userId);
  }

  Future<void> createAccount({
    required String name,
    required String currencyCode,
    double balance = 0,
    bool isPrimary = false,
  }) async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _accountRepository.createAccount(
        userId: userId,
        name: name,
        currencyCode: currencyCode,
        balance: balance,
        isPrimary: isPrimary,
      );
    } catch (e) {
      _errorMessage = 'Erreur lors de la creation : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAccount({
    required String id,
    String? name,
    double? balance,
  }) async {
    try {
      await _accountRepository.updateAccount(
        id: id,
        name: name,
        balance: balance,
      );
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la mise a jour : $e';
      notifyListeners();
    }
  }

  Future<void> deleteAccount(String id) async {
    try {
      await _accountRepository.deleteAccount(id);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur : $e';
      notifyListeners();
    }
  }
}
