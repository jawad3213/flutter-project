import '../../services/supabase/supabase_auth_service.dart';
import '../../services/supabase/supabase_data_service.dart';
import '../../services/local/local_database_service.dart';
import '../../services/sync/sync_service.dart';

class BootstrapRepository {
  BootstrapRepository({
    required this.authService,
    required this.dataService,
    required this.localDatabaseService,
    required this.syncService,
  });

  final SupabaseAuthService authService;
  final SupabaseDataService dataService;
  final LocalDatabaseService localDatabaseService;
  final SyncService syncService;

  Future<bool> requiresOnboarding() async {
    final String? userId = authService.currentUserId;
    if (userId == null) {
      return false;
    }

    try {
      await syncService.syncNow();
    } catch (_) {
      // Local state is still sufficient when synchronization is unavailable.
    }

    final localProfile = await localDatabaseService.getProfile(userId);
    if (localProfile?.onboardingCompleted == true) {
      return false;
    }
    if (await _hasCompletedOnboardingLocally(userId, localProfile)) {
      await _markOnboardingCompletedLocally(
        userId: userId,
        fullName: localProfile?.fullName,
        preferredCurrencyCode: localProfile?.preferredCurrencyCode,
      );
      return false;
    }

    try {
      final Map<String, dynamic>? remoteProfile = await dataService
          .fetchProfile(userId);
      if (remoteProfile != null) {
        bool completed = remoteProfile['onboarding_completed'] == true;
        completed = completed || _profileLooksCompleted(remoteProfile);
        completed = completed || await _hasCompletedOnboardingRemotely(userId);
        await localDatabaseService.saveRemoteProfile(
          id: userId,
          fullName: remoteProfile['full_name'] as String?,
          preferredCurrencyCode:
              remoteProfile['preferred_currency_code'] as String?,
          onboardingCompleted: completed,
          createdAt: _date(remoteProfile['created_at']),
          updatedAt: _date(remoteProfile['updated_at']),
        );
        if (completed) {
          await _markOnboardingCompletedLocally(
            userId: userId,
            fullName: remoteProfile['full_name'] as String?,
            preferredCurrencyCode:
                remoteProfile['preferred_currency_code'] as String?,
          );
        }
        return !completed;
      }
    } catch (_) {
      // A missing local profile means onboarding is the safe offline fallback.
    }

    if (await _hasCompletedOnboardingRemotely(userId)) {
      await _markOnboardingCompletedLocally(userId: userId);
      return false;
    }

    return true;
  }

  Future<bool> _hasCompletedOnboardingLocally(
    String userId,
    dynamic localProfile,
  ) async {
    if (localProfile?.preferredCurrencyCode != null) {
      return true;
    }

    final primaryAccount = await localDatabaseService.getPrimaryAccount(userId);
    if (primaryAccount != null) {
      return true;
    }

    final accounts = await localDatabaseService.getAccounts(userId);
    return accounts.isNotEmpty;
  }

  Future<bool> _hasCompletedOnboardingRemotely(String userId) async {
    try {
      final List<Map<String, dynamic>> accounts = await dataService.fetchAccounts(
        userId,
      );
      return accounts.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  bool _profileLooksCompleted(Map<String, dynamic> profile) {
    return profile['preferred_currency_code'] != null;
  }

  Future<void> _markOnboardingCompletedLocally({
    required String userId,
    String? fullName,
    String? preferredCurrencyCode,
  }) {
    return localDatabaseService.upsertProfile(
      id: userId,
      fullName: fullName,
      preferredCurrencyCode: preferredCurrencyCode,
      onboardingCompleted: true,
    );
  }

  DateTime? _date(Object? value) {
    return value == null
        ? null
        : DateTime.tryParse(value.toString())?.toLocal();
  }
}
