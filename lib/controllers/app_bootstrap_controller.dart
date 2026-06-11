import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/repositories/bootstrap_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

class AppBootstrapController extends ChangeNotifier {
  AppBootstrapController({
    required BootstrapRepository repository,
    required SupabaseAuthService authService,
  }) : _repository = repository,
       _authService = authService;

  final BootstrapRepository _repository;
  final SupabaseAuthService _authService;

  StreamSubscription<AuthState>? _authSubscription;
  bool _isReady = false;
  bool _onboardingRequired = false;
  bool _passwordRecoveryRequired = false;

  bool get isReady => _isReady;
  bool get isAuthenticated => _authService.currentUser != null;
  bool get onboardingRequired => _onboardingRequired;
  bool get passwordRecoveryRequired => _passwordRecoveryRequired;

  Future<void> initialize() async {
    if (_isReady) {
      return;
    }

    await refresh();
    _authSubscription ??= _authService.authStateChanges.listen((state) async {
      _passwordRecoveryRequired =
          state.event == AuthChangeEvent.passwordRecovery;
      await refresh();
    });
    _isReady = true;
    notifyListeners();
  }

  Future<void> refresh() async {
    _onboardingRequired = await _repository.requiresOnboarding();
    notifyListeners();
  }

  void markOnboardingCompleted() {
    if (!_onboardingRequired) {
      return;
    }
    _onboardingRequired = false;
    notifyListeners();
  }

  void markPasswordRecoveryCompleted() {
    if (!_passwordRecoveryRequired) {
      return;
    }
    _passwordRecoveryRequired = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
