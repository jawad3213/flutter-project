import 'package:flutter/foundation.dart';

import '../models/app_database.dart';
import '../models/repositories/reminder_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

class ReminderController extends ChangeNotifier {
  ReminderController({
    required SupabaseAuthService authService,
    required ReminderRepository reminderRepository,
  }) : _authService = authService,
       _reminderRepository = reminderRepository;

  final SupabaseAuthService _authService;
  final ReminderRepository _reminderRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Stream<List<Reminder>> watchReminders() {
    final String? userId = _authService.currentUserId;
    return userId == null
        ? const Stream<List<Reminder>>.empty()
        : _reminderRepository.watchReminders(userId);
  }

  Future<bool> createReminder({
    required String title,
    required String entryType,
    required String frequency,
    required DateTime startDate,
    String? accountId,
    String? categoryId,
    double? amount,
    DateTime? endDate,
    String? reminderTime,
    bool autoAdd = false,
  }) async {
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
      await _reminderRepository.createReminder(
        userId: userId,
        title: title,
        entryType: entryType,
        frequency: frequency,
        startDate: startDate,
        accountId: accountId,
        categoryId: categoryId,
        amount: amount,
        endDate: endDate,
        reminderTime: reminderTime,
        autoAdd: autoAdd,
      );
      return true;
    } catch (error) {
      _errorMessage = 'Erreur lors de la creation : $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteReminder(String id) async {
    _errorMessage = null;
    try {
      await _reminderRepository.deleteReminder(id);
      return true;
    } catch (error) {
      _errorMessage = 'Erreur lors de la suppression : $error';
      notifyListeners();
      return false;
    }
  }
}
