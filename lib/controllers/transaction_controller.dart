import 'package:flutter/foundation.dart';

import '../models/app_database.dart';
import '../models/repositories/financial_entry_repository.dart';
import '../models/transaction_photo_draft.dart';
import '../services/supabase/supabase_auth_service.dart';

/// Manages the add-transaction and transaction-list features.
class TransactionController extends ChangeNotifier {
  TransactionController({
    required SupabaseAuthService authService,
    required FinancialEntryRepository entryRepository,
  }) : _authService = authService,
       _entryRepository = entryRepository;

  final SupabaseAuthService _authService;
  final FinancialEntryRepository _entryRepository;

  // ── State ─────────────────────────────────────────────────────────────

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _lastSaveSuccess = false;
  bool get lastSaveSuccess => _lastSaveSuccess;

  // ── Create ────────────────────────────────────────────────────────────

  /// Adds a new financial entry and updates the account balance.
  Future<void> addTransaction({
    required String accountId,
    required String entryType,
    required double amount,
    required DateTime entryDate,
    String? categoryId,
    String? note,
    Set<String> tagNames = const <String>{},
    List<TransactionPhotoDraft> photos = const <TransactionPhotoDraft>[],
  }) async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      _errorMessage = 'Vous devez etre connecte pour ajouter une transaction.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _lastSaveSuccess = false;
    notifyListeners();

    try {
      await _entryRepository.createEntryAndUpdateBalance(
        userId: userId,
        accountId: accountId,
        entryType: entryType,
        amount: amount,
        entryDate: entryDate,
        categoryId: categoryId,
        note: note,
        tagNames: tagNames,
        photos: photos,
      );

      _lastSaveSuccess = true;
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'ajout : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────

  /// Deletes a financial entry and reverses the balance update.
  Future<bool> deleteTransaction(String entryId) async {
    _errorMessage = null;
    try {
      await _entryRepository.deleteEntryAndRestoreBalance(entryId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression : $e';
      notifyListeners();
      return false;
    }
  }

  // ── Queries ───────────────────────────────────────────────────────────

  Stream<List<FinancialEntry>> watchAllEntries() {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return const Stream<List<FinancialEntry>>.empty();
    }
    return _entryRepository.watchAllEntries(userId);
  }

  Stream<List<EntryTag>> watchTags() {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return const Stream<List<EntryTag>>.empty();
    }
    return _entryRepository.watchTags(userId);
  }

  Stream<List<EntryTag>> watchTagsForEntry(String entryId) {
    return _entryRepository.watchTagsForEntry(entryId);
  }

  Stream<List<EntryAttachment>> watchAttachments(String entryId) {
    return _entryRepository.watchAttachments(entryId);
  }

  Stream<List<FinancialEntry>> watchEntries(String entryType) {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return const Stream<List<FinancialEntry>>.empty();
    }
    return _entryRepository.watchEntries(userId, entryType);
  }

  Future<List<FinancialEntry>> getEntriesByDateRange(
    String entryType,
    DateTime start,
    DateTime end,
  ) async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return <FinancialEntry>[];
    }
    return _entryRepository.getEntriesByDateRange(
      userId,
      entryType,
      start,
      end,
    );
  }

  void clearError() {
    _errorMessage = null;
    _lastSaveSuccess = false;
    notifyListeners();
  }
}
