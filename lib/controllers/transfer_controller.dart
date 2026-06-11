import 'package:flutter/foundation.dart';

import '../models/app_database.dart';
import '../models/repositories/transfer_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

class TransferController extends ChangeNotifier {
  TransferController({
    required SupabaseAuthService authService,
    required TransferRepository transferRepository,
  }) : _authService = authService,
       _transferRepository = transferRepository;

  final SupabaseAuthService _authService;
  final TransferRepository _transferRepository;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Stream<List<Transfer>> watchTransfers() {
    final String? userId = _authService.currentUserId;
    return userId == null
        ? const Stream<List<Transfer>>.empty()
        : _transferRepository.watchTransfers(userId);
  }

  Future<bool> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  }) async {
    final String? userId = _authService.currentUserId;
    if (userId == null || fromAccountId == toAccountId || amount <= 0) {
      _errorMessage = 'Transfert invalide.';
      notifyListeners();
      return false;
    }

    try {
      await _transferRepository.createTransfer(
        userId: userId,
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        transferDate: transferDate,
        note: note,
      );
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Erreur lors du transfert : $error';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransfer(String id) async {
    try {
      await _transferRepository.deleteTransfer(id);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Erreur lors de la suppression : $error';
      notifyListeners();
      return false;
    }
  }
}
