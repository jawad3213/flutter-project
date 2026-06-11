import 'package:flutter/foundation.dart' hide Category;

import '../models/app_database.dart';
import '../models/repositories/category_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

/// Manages category CRUD and default seeding.
class CategoryController extends ChangeNotifier {
  CategoryController({
    required SupabaseAuthService authService,
    required CategoryRepository categoryRepository,
  }) : _authService = authService,
       _categoryRepository = categoryRepository;

  final SupabaseAuthService _authService;
  final CategoryRepository _categoryRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Stream<List<Category>> watchCategories(String entryType) {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return const Stream<List<Category>>.empty();
    }
    return _categoryRepository.watchCategories(userId, entryType);
  }

  Stream<List<Category>> watchAllCategories() {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return const Stream<List<Category>>.empty();
    }
    return _categoryRepository.watchAllCategories(userId);
  }

  Future<void> createCategory({
    required String name,
    required String entryType,
    String? iconName,
    String? colorHex,
    double? plannedAmount,
  }) async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    if (plannedAmount != null && plannedAmount < 0) {
      _errorMessage = 'Le montant prevu ne peut pas etre negatif.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      await _categoryRepository.createCategory(
        userId: userId,
        name: name,
        entryType: entryType,
        iconName: iconName,
        colorHex: colorHex,
        plannedAmount: plannedAmount,
      );
    } catch (e) {
      _errorMessage = 'Erreur : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateCategory({
    required String id,
    String? name,
    String? iconName,
    String? colorHex,
    double? plannedAmount,
  }) async {
    try {
      await _categoryRepository.updateCategory(
        id: id,
        name: name,
        iconName: iconName,
        colorHex: colorHex,
        plannedAmount: plannedAmount,
      );
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur : $e';
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _categoryRepository.deleteCategory(id);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur : $e';
      notifyListeners();
    }
  }

  Future<void> seedDefaults() async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return;
    }
    await _categoryRepository.seedDefaultCategories(userId);
  }
}
