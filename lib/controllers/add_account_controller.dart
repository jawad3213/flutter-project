import 'package:flutter/foundation.dart';

import '../models/repositories/account_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

class AddAccountController extends ChangeNotifier {
  AddAccountController({
    required SupabaseAuthService authService,
    required AccountRepository accountRepository,
  }) : _authService = authService,
       _accountRepository = accountRepository;

  final SupabaseAuthService _authService;
  final AccountRepository _accountRepository;

  int _selectedIconIndex = 0;
  int get selectedIconIndex => _selectedIconIndex;

  int _selectedColorIndex = 1;
  int get selectedColorIndex => _selectedColorIndex;

  String _currencyCode = 'MAD';
  String get currencyCode => _currencyCode;

  bool _excludeFromTotal = false;
  bool get excludeFromTotal => _excludeFromTotal;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _nameError;
  String? get nameError => _nameError;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void selectIcon(int index) {
    if (_selectedIconIndex == index) return;
    _selectedIconIndex = index;
    notifyListeners();
  }

  void selectColor(int index) {
    if (_selectedColorIndex == index) return;
    _selectedColorIndex = index;
    notifyListeners();
  }

  void selectCurrency(String currencyCode) {
    if (_currencyCode == currencyCode) return;
    _currencyCode = currencyCode;
    notifyListeners();
  }

  void setExcludeFromTotal(bool value) {
    if (_excludeFromTotal == value) return;
    _excludeFromTotal = value;
    notifyListeners();
  }

  void clearNameError() {
    if (_nameError == null) return;
    _nameError = null;
    notifyListeners();
  }

  Future<bool> submit({
    required String name,
    required String balanceText,
  }) async {
    final String trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      _nameError = 'Saisissez un nom de compte';
      notifyListeners();
      return false;
    }

    final String? userId = _authService.currentUserId;
    if (userId == null) {
      _errorMessage = 'Votre session a expire. Reconnectez-vous.';
      notifyListeners();
      return false;
    }

    final double balance =
        double.tryParse(balanceText.trim().replaceAll(',', '.')) ?? 0;
    _isSaving = true;
    _nameError = null;
    _errorMessage = null;
    notifyListeners();

    try {
      await _accountRepository.createAccount(
        userId: userId,
        name: trimmedName,
        currencyCode: _currencyCode,
        balance: balance,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Impossible d’ajouter le compte pour le moment.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
