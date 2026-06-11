import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase/supabase_auth_service.dart';
import 'app_bootstrap_controller.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required SupabaseAuthService authService,
    required AppBootstrapController appBootstrapController,
  }) : _authService = authService,
       _appBootstrapController = appBootstrapController;

  final SupabaseAuthService _authService;
  final AppBootstrapController _appBootstrapController;

  bool _isLoading = false;
  String? _errorMessage;
  String? _errorCode;
  bool _emailConfirmationRequired = false;
  bool _onboardingRequired = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get errorCode => _errorCode;
  bool get isAuthenticated => _authService.currentUser != null;
  bool get emailConfirmationRequired => _emailConfirmationRequired;
  bool get onboardingRequired => _onboardingRequired;

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _emailConfirmationRequired = false;
    await _runGuarded(() async {
      final response = await _authService.signUp(
        email: email,
        password: password,
        data: <String, dynamic>{'full_name': fullName},
      );

      final user = response.user;
      _emailConfirmationRequired = user != null && response.session == null;
      if (user != null && response.session != null) {
        await _refreshOnboardingState();
      }
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    await _runGuarded(() async {
      final response = await _authService.signIn(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        _onboardingRequired = false;
        return;
      }
      await _refreshOnboardingState();
    });
  }

  Future<void> signOut() async {
    await _runGuarded(() async {
      await _authService.signOut();
      _onboardingRequired = false;
      await _appBootstrapController.refresh();
    });
  }

  Future<void> resetPassword(String email) async {
    await _runGuarded(() => _authService.resetPassword(email));
  }

  Future<void> updatePassword(String password) async {
    await _runGuarded(() => _authService.updatePassword(password));
  }

  Future<void> signInWithGoogle() async {
    await _runGuarded(() async {
      await _authService.signInWithGoogle();
      if (_authService.currentUser != null) {
        await _refreshOnboardingState();
      }
    });
  }

  void markOnboardingCompleted() {
    _onboardingRequired = false;
    notifyListeners();
  }

  Future<void> _refreshOnboardingState() async {
    await _appBootstrapController.refresh();
    _onboardingRequired = _appBootstrapController.onboardingRequired;
  }

  Future<void> _runGuarded(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    _errorCode = null;
    notifyListeners();

    try {
      await action();
    } on AuthException catch (error) {
      _errorCode = error.code;
      _errorMessage = _friendlyAuthMessage(error);
    } catch (error) {
      _errorMessage = 'Une erreur inattendue est survenue. Veuillez reessayer.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _friendlyAuthMessage(AuthException error) {
    switch (error.code) {
      case 'over_email_send_rate_limit':
        return 'Un email a deja ete envoye. Attendez environ 50 secondes, '
            'puis verifiez votre boite de reception ou connectez-vous.';
      case 'user_already_exists':
        return 'Un compte existe deja avec cette adresse email. '
            'Essayez de vous connecter.';
      case 'invalid_credentials':
        return 'Adresse email ou mot de passe incorrect.';
      case 'email_not_confirmed':
        return 'Confirmez votre adresse email avant de vous connecter.';
      case 'weak_password':
        return 'Le mot de passe est trop faible.';
      default:
        return error.message;
    }
  }
}
