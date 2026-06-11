import 'package:flutter/foundation.dart';

import '../models/repositories/onboarding_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

/// Manages onboarding state: currency → balance → default seeding → complete.
class OnboardingController extends ChangeNotifier {
  OnboardingController({
    required SupabaseAuthService authService,
    required OnboardingRepository onboardingRepository,
  }) : _authService = authService,
       _onboardingRepository = onboardingRepository;

  final SupabaseAuthService _authService;
  final OnboardingRepository _onboardingRepository;

  // ── State ─────────────────────────────────────────────────────────────

  String _currencyCode = 'MAD';
  String get currencyCode => _currencyCode;

  double _initialBalance = 0;
  double get initialBalance => _initialBalance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  String? _activeUserId;

  // ── Currency ──────────────────────────────────────────────────────────

  void setCurrency(String code) {
    _currencyCode = code;
    notifyListeners();
  }

  void prepareForCurrentUser() {
    final String? userId = _authService.currentUserId;
    if (_activeUserId == userId) {
      return;
    }
    _activeUserId = userId;
    _currencyCode = 'MAD';
    _initialBalance = 0;
    _errorMessage = null;
  }

  // ── Balance ───────────────────────────────────────────────────────────

  void setInitialBalance(double balance) {
    _initialBalance = balance;
    notifyListeners();
  }

  // ── Complete Onboarding ───────────────────────────────────────────────

  /// Called when the user finishes onboarding. Creates:
  /// 1. Profile with currency preference
  /// 2. Primary account with initial balance
  /// 3. Default categories (8 expense + 4 income)
  Future<bool> completeOnboarding() async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      _errorMessage = 'Utilisateur non connecte.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _onboardingRepository.complete(
        userId: userId,
        currencyCode: _currencyCode,
        initialBalance: _initialBalance,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur : $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _currencyCode = 'MAD';
    _initialBalance = 0;
    _errorMessage = null;
    notifyListeners();
  }
}
