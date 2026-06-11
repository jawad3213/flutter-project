import 'package:flutter/foundation.dart';

import '../models/app_database.dart';
import '../models/repositories/account_repository.dart';
import '../models/repositories/financial_entry_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

enum GraphEntryFilter { general, expenses, income }

enum GraphGrouping { year, month, week, day }

class GraphiquesController extends ChangeNotifier {
  GraphiquesController({
    required SupabaseAuthService authService,
    required AccountRepository accountRepository,
    required FinancialEntryRepository entryRepository,
  }) : _authService = authService,
       _accountRepository = accountRepository,
       _entryRepository = entryRepository;

  final SupabaseAuthService _authService;
  final AccountRepository _accountRepository;
  final FinancialEntryRepository _entryRepository;

  int _year = DateTime.now().year;
  int get year => _year;

  GraphEntryFilter _entryFilter = GraphEntryFilter.expenses;
  GraphEntryFilter get entryFilter => _entryFilter;

  GraphGrouping _grouping = GraphGrouping.month;
  GraphGrouping get grouping => _grouping;

  List<GraphPoint> _points = const <GraphPoint>[];
  List<GraphPoint> get points => _points;

  List<FinancialEntry> _yearEntries = const <FinancialEntry>[];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _currencyCode = 'MAD';
  String get currencyCode => _currencyCode;

  Future<void> loadYear([int? year]) async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return;
    }
    _year = year ?? _year;
    _isLoading = true;
    notifyListeners();

    final DateTime start = DateTime(_year);
    final DateTime end = DateTime(_year + 1);
    final List<Account> accounts = await _accountRepository.getAccounts(userId);
    final Account? primary = accounts
        .where((Account account) => account.isPrimary)
        .firstOrNull;
    _currencyCode =
        primary?.currencyCode ??
        (accounts.isEmpty ? 'MAD' : accounts.first.currencyCode);
    final Set<String> accountIds = accounts
        .where((Account account) => account.currencyCode == _currencyCode)
        .map((Account account) => account.id)
        .toSet();
    _yearEntries =
        (await _entryRepository.getAllEntriesByDateRange(userId, start, end))
            .where(
              (FinancialEntry entry) => accountIds.contains(entry.accountId),
            )
            .toList();
    _rebuildPoints();
    _isLoading = false;
    notifyListeners();
  }

  void setEntryFilter(GraphEntryFilter filter) {
    if (_entryFilter == filter) {
      return;
    }
    _entryFilter = filter;
    notifyListeners();
  }

  void setGrouping(GraphGrouping grouping) {
    if (_grouping == grouping) {
      return;
    }
    _grouping = grouping;
    _rebuildPoints();
    notifyListeners();
  }

  void previousYear() => loadYear(_year - 1);

  void nextYear() => loadYear(_year + 1);

  void _rebuildPoints() {
    _points = switch (_grouping) {
      GraphGrouping.year => <GraphPoint>[
        _pointForEntries('$_year', _yearEntries),
      ],
      GraphGrouping.month => List<GraphPoint>.generate(12, (int index) {
        return _pointForEntries(
          _monthLabels[index],
          _yearEntries.where(
            (FinancialEntry entry) => entry.entryDate.month == index + 1,
          ),
        );
      }),
      GraphGrouping.week => List<GraphPoint>.generate(53, (int index) {
        return _pointForEntries(
          '${index + 1}',
          _yearEntries.where(
            (FinancialEntry entry) => _weekNumber(entry.entryDate) == index + 1,
          ),
        );
      }),
      GraphGrouping.day => List<GraphPoint>.generate(
        DateTime(_year + 1).difference(DateTime(_year)).inDays,
        (int index) {
          final DateTime day = DateTime(_year).add(Duration(days: index));
          return _pointForEntries(
            '${day.day}/${day.month}',
            _yearEntries.where(
              (FinancialEntry entry) =>
                  entry.entryDate.year == day.year &&
                  entry.entryDate.month == day.month &&
                  entry.entryDate.day == day.day,
            ),
          );
        },
      ),
    };
  }

  static GraphPoint _pointForEntries(
    String label,
    Iterable<FinancialEntry> entries,
  ) {
    double expenses = 0;
    double income = 0;
    for (final FinancialEntry entry in entries) {
      if (entry.entryType == 'expense') {
        expenses += entry.amount;
      } else if (entry.entryType == 'income') {
        income += entry.amount;
      }
    }
    return GraphPoint(label: label, expenses: expenses, income: income);
  }

  static int _weekNumber(DateTime date) {
    final DateTime firstDay = DateTime(date.year);
    final int dayOfYear = date.difference(firstDay).inDays + 1;
    return ((dayOfYear + firstDay.weekday - 2) ~/ 7) + 1;
  }

  static const List<String> _monthLabels = <String>[
    'jan.',
    'fév.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];
}

class GraphPoint {
  const GraphPoint({
    required this.label,
    required this.expenses,
    required this.income,
  });

  final String label;
  final double expenses;
  final double income;
}
