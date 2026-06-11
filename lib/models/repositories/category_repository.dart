import 'package:uuid/uuid.dart';

import '../../models/app_database.dart';
import '../../models/onboarding_data.dart';
import '../../services/local/local_database_service.dart';
import '../../services/supabase/supabase_data_service.dart';

class CategoryRepository {
  const CategoryRepository({
    required this.localDatabaseService,
    required this.dataService,
  });

  final LocalDatabaseService localDatabaseService;
  final SupabaseDataService dataService;
  static const Uuid _uuid = Uuid();

  // ── Queries ───────────────────────────────────────────────────────────

  Stream<List<Category>> watchCategories(String userId, String entryType) {
    return localDatabaseService.watchCategories(userId, entryType);
  }

  Stream<List<Category>> watchAllCategories(String userId) {
    return localDatabaseService.watchAllCategories(userId);
  }

  Future<List<Category>> getCategories(String userId, String entryType) {
    return localDatabaseService.getCategories(userId, entryType);
  }

  // ── Mutations ─────────────────────────────────────────────────────────

  Future<void> createCategory({
    required String userId,
    required String name,
    required String entryType,
    String? iconName,
    String? colorHex,
    double? plannedAmount,
    String? id,
  }) {
    return localDatabaseService.createCategory(
      userId: userId,
      name: name,
      entryType: entryType,
      iconName: iconName,
      colorHex: colorHex,
      plannedAmount: plannedAmount,
      id: id,
    );
  }

  Future<void> updateCategory({
    required String id,
    String? name,
    String? iconName,
    String? colorHex,
    double? plannedAmount,
  }) {
    return localDatabaseService.updateCategory(
      id: id,
      name: name,
      iconName: iconName,
      colorHex: colorHex,
      plannedAmount: plannedAmount,
    );
  }

  Future<void> deleteCategory(String id) {
    return localDatabaseService.deleteCategory(id);
  }

  // ── Default Seeding ───────────────────────────────────────────────────

  Future<void> seedDefaultCategories(String userId) async {
    for (final OnboardingCategorySeed category
        in OnboardingData.defaultCategories) {
      await createCategory(
        userId: userId,
        name: category.name,
        entryType: category.entryType,
        iconName: category.iconName,
        colorHex: category.colorHex,
        id: _uuid.v5(
          Namespace.url.value,
          'financial-nurturing:$userId:${category.entryType}:${category.name}',
        ),
      );
    }
  }
}
