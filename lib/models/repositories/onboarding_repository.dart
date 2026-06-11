import 'package:uuid/uuid.dart';

import '../../services/local/local_database_service.dart';
import '../../services/sync/sync_service.dart';
import '../onboarding_data.dart';

class OnboardingRepository {
  const OnboardingRepository({
    required LocalDatabaseService localDatabaseService,
    required SyncService syncService,
  }) : _localDatabaseService = localDatabaseService,
       _syncService = syncService;

  final LocalDatabaseService _localDatabaseService;
  final SyncService _syncService;

  static const Uuid _uuid = Uuid();
  static final String _namespace = Namespace.url.value;

  Future<void> complete({
    required String userId,
    required String currencyCode,
    required double initialBalance,
  }) async {
    final String accountId = _uuid.v5(
      _namespace,
      'financial-nurturing:$userId:primary-account',
    );
    final Map<String, String> categoryIds = <String, String>{
      for (final OnboardingCategorySeed category
          in OnboardingData.defaultCategories)
        '${category.entryType}:${category.name}': _uuid.v5(
          _namespace,
          'financial-nurturing:$userId:${category.entryType}:${category.name}',
        ),
    };

    await _localDatabaseService.completeOnboarding(
      userId: userId,
      currencyCode: currencyCode,
      initialBalance: initialBalance,
      primaryAccountId: accountId,
      categories: OnboardingData.defaultCategories,
      categoryIds: categoryIds,
    );

    try {
      await _syncService.syncNow();
    } catch (_) {
      // Local completion remains queued for the next automatic sync.
    }
  }
}
