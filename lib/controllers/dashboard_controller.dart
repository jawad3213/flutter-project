import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;

import '../models/app_database.dart';
import '../models/currency_balance_summary.dart';
import '../models/repositories/account_repository.dart';
import '../models/repositories/category_repository.dart';
import '../models/repositories/financial_entry_repository.dart';
import '../services/supabase/supabase_auth_service.dart';

/// Aggregates dashboard data: total balance, period expenses/income,
/// category breakdown, and the selected time filter.
class DashboardController extends ChangeNotifier {
  DashboardController({
    required SupabaseAuthService authService,
    required AccountRepository accountRepository,
    required CategoryRepository categoryRepository,
    required FinancialEntryRepository entryRepository,
  }) : _authService = authService,
       _accountRepository = accountRepository,
       _categoryRepository = categoryRepository,
       _entryRepository = entryRepository;

  final SupabaseAuthService _authService;
  final AccountRepository _accountRepository;
  final CategoryRepository _categoryRepository;
  final FinancialEntryRepository _entryRepository;

  // ── State ─────────────────────────────────────────────────────────────

  List<Account> _accounts = <Account>[];
  List<Account> get accounts => _accounts;

  CurrencyBalanceSummary _balanceSummary = CurrencyBalanceSummary.fromAccounts(
    const <Account>[],
  );
  CurrencyBalanceSummary get balanceSummary => _balanceSummary;

  double _periodExpenses = 0;
  double get periodExpenses => _periodExpenses;

  double _periodIncome = 0;
  double get periodIncome => _periodIncome;

  List<CategorySummary> _categoryBreakdown = <CategorySummary>[];
  List<CategorySummary> get categoryBreakdown => _categoryBreakdown;

  List<CategorySummary> _incomeCategoryBreakdown = <CategorySummary>[];
  List<CategorySummary> get incomeCategoryBreakdown => _incomeCategoryBreakdown;

  String _selectedEntryType = 'expense';
  String get selectedEntryType => _selectedEntryType;
  bool get showingExpenses => _selectedEntryType == 'expense';
  double get selectedPeriodTotal =>
      showingExpenses ? _periodExpenses : _periodIncome;
  List<CategorySummary> get selectedCategoryBreakdown =>
      showingExpenses ? _categoryBreakdown : _incomeCategoryBreakdown;

  List<FinancialEntry> _recentEntries = <FinancialEntry>[];
  List<FinancialEntry> get recentEntries => _recentEntries;

  /// Current filter period.
  String _periodLabel = 'Semaine';
  String get periodLabel => _periodLabel;

  DateTime _periodStart = _startOfWeek(DateTime.now());
  DateTime get periodStart => _periodStart;

  DateTime _periodEnd = _endOfWeek(DateTime.now());
  DateTime get periodEnd => _periodEnd;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _currencyCode;
  String get currencyCode => _currencyCode ?? 'MAD';

  StreamSubscription<List<Account>>? _accountsSub;
  StreamSubscription<List<FinancialEntry>>? _entriesSub;
  String? _activeUserId;
  int _refreshGeneration = 0;

  // ── Init ──────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return;
    }
    if (_activeUserId == userId &&
        _accountsSub != null &&
        _entriesSub != null) {
      return;
    }

    await _accountsSub?.cancel();
    await _entriesSub?.cancel();
    _activeUserId = userId;
    _isLoading = true;
    notifyListeners();

    _setAccounts(await _accountRepository.getAccounts(userId));

    _accountsSub = _accountRepository.watchAccounts(userId).listen((
      List<Account> accounts,
    ) {
      _setAccounts(accounts);
      _scheduleRefresh();
    });

    _entriesSub = _entryRepository
        .watchAllEntries(userId)
        .listen((_) => _scheduleRefresh());

    await _refreshPeriodData();
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _accountsSub?.cancel();
    _entriesSub?.cancel();
    super.dispose();
  }

  // ── Period Navigation ─────────────────────────────────────────────────

  void setPeriod(String label) {
    _periodLabel = label;
    final DateTime now = DateTime.now();

    switch (label) {
      case 'Jour':
        _periodStart = DateTime(now.year, now.month, now.day);
        _periodEnd = _periodStart.add(const Duration(days: 1));
      case 'Semaine':
        _periodStart = _startOfWeek(now);
        _periodEnd = _endOfWeek(now);
      case 'Mois':
        _periodStart = DateTime(now.year, now.month);
        _periodEnd = DateTime(now.year, now.month + 1);
      case 'Annee':
        _periodStart = DateTime(now.year);
        _periodEnd = DateTime(now.year + 1);
      default:
        _periodStart = _startOfWeek(now);
        _periodEnd = _endOfWeek(now);
    }

    _scheduleRefresh();
    notifyListeners();
  }

  void setEntryType(String entryType) {
    if (entryType != 'expense' && entryType != 'income') {
      return;
    }
    if (_selectedEntryType == entryType) {
      return;
    }
    _selectedEntryType = entryType;
    notifyListeners();
  }

  void setCustomPeriod(DateTime start, DateTime end) {
    _periodLabel = 'Periode';
    _periodStart = DateTime(start.year, start.month, start.day);
    _periodEnd = DateTime(
      end.year,
      end.month,
      end.day,
    ).add(const Duration(days: 1));
    _scheduleRefresh();
    notifyListeners();
  }

  void previousPeriod() {
    _movePeriod(-1);
    _scheduleRefresh();
    notifyListeners();
  }

  void nextPeriod() {
    _movePeriod(1);
    _scheduleRefresh();
    notifyListeners();
  }

  // ── Private ───────────────────────────────────────────────────────────

  Future<void> _refreshPeriodData() async {
    final int generation = ++_refreshGeneration;
    final String? userId = _authService.currentUserId;
    if (userId == null) {
      return;
    }

    final DateTime periodStart = _periodStart;
    final DateTime periodEnd = _periodEnd;
    final String selectedCurrency = currencyCode;
    final Set<String> accountIds = _accounts
        .where((Account account) => account.currencyCode == selectedCurrency)
        .map((Account account) => account.id)
        .toSet();
    final List<FinancialEntry> entries =
        (await _entryRepository.getAllEntriesByDateRange(
              userId,
              periodStart,
              periodEnd,
            ))
            .where(
              (FinancialEntry entry) => accountIds.contains(entry.accountId),
            )
            .toList();

    _periodExpenses = entries
        .where((FinancialEntry entry) => entry.entryType == 'expense')
        .fold<double>(
          0,
          (double total, FinancialEntry entry) => total + entry.amount,
        );
    _periodIncome = entries
        .where((FinancialEntry entry) => entry.entryType == 'income')
        .fold<double>(
          0,
          (double total, FinancialEntry entry) => total + entry.amount,
        );

    final Map<String?, double> expensesByCategory = _groupByCategory(
      entries,
      'expense',
    );
    final Map<String?, double> incomeByCategory = _groupByCategory(
      entries,
      'income',
    );

    final List<Category> expenseCategories = await _categoryRepository
        .getCategories(userId, 'expense');
    final List<Category> incomeCategories = await _categoryRepository
        .getCategories(userId, 'income');
    if (generation != _refreshGeneration ||
        userId != _authService.currentUserId ||
        periodStart != _periodStart ||
        periodEnd != _periodEnd ||
        selectedCurrency != currencyCode) {
      return;
    }
    _categoryBreakdown = _buildCategorySummaries(
      expensesByCategory,
      expenseCategories,
    );
    _incomeCategoryBreakdown = _buildCategorySummaries(
      incomeByCategory,
      incomeCategories,
    );

    _recentEntries = entries;

    notifyListeners();
  }

  void _scheduleRefresh() {
    unawaited(_refreshPeriodData());
  }

  void _movePeriod(int direction) {
    switch (_periodLabel) {
      case 'Jour':
        _periodStart = _periodStart.add(Duration(days: direction));
        _periodEnd = _periodStart.add(const Duration(days: 1));
      case 'Semaine':
        _periodStart = _periodStart.add(Duration(days: 7 * direction));
        _periodEnd = _periodStart.add(const Duration(days: 7));
      case 'Mois':
        _periodStart = DateTime(
          _periodStart.year,
          _periodStart.month + direction,
        );
        _periodEnd = DateTime(_periodStart.year, _periodStart.month + 1);
      case 'Annee':
        _periodStart = DateTime(_periodStart.year + direction);
        _periodEnd = DateTime(_periodStart.year + 1);
      case 'Periode':
        final int dayCount = _periodEnd.difference(_periodStart).inDays;
        _periodStart = _periodStart.add(Duration(days: dayCount * direction));
        _periodEnd = _periodStart.add(Duration(days: dayCount));
      default:
        _periodStart = _periodStart.add(Duration(days: 7 * direction));
        _periodEnd = _periodStart.add(const Duration(days: 7));
    }
  }

  void _setAccounts(List<Account> accounts) {
    _accounts = accounts;
    _balanceSummary = CurrencyBalanceSummary.fromAccounts(accounts);
    final Account? primary = accounts
        .where((Account account) => account.isPrimary)
        .firstOrNull;
    _currencyCode =
        primary?.currencyCode ??
        (accounts.isEmpty ? null : accounts.first.currencyCode);
    notifyListeners();
  }

  static DateTime _startOfWeek(DateTime date) {
    final int weekday = date.weekday;
    return DateTime(date.year, date.month, date.day - (weekday - 1));
  }

  static DateTime _endOfWeek(DateTime date) {
    final DateTime start = _startOfWeek(date);
    return start.add(const Duration(days: 7));
  }

  static Map<String?, double> _groupByCategory(
    List<FinancialEntry> entries,
    String entryType,
  ) {
    final Map<String?, double> totals = <String?, double>{};
    for (final FinancialEntry entry in entries.where(
      (FinancialEntry entry) => entry.entryType == entryType,
    )) {
      totals.update(
        entry.categoryId,
        (double total) => total + entry.amount,
        ifAbsent: () => entry.amount,
      );
    }
    return totals;
  }

  static List<CategorySummary> _buildCategorySummaries(
    Map<String?, double> totals,
    List<Category> categories,
  ) {
    final Map<String, Category> categoryMap = <String, Category>{
      for (final Category category in categories) category.id: category,
    };
    return totals.entries.map((MapEntry<String?, double> entry) {
      final Category? category = entry.key == null
          ? null
          : categoryMap[entry.key!];
      return CategorySummary(
        categoryId: entry.key,
        name: category?.name ?? 'Autre',
        colorHex: category?.colorHex ?? 'FF607D8B',
        iconName: category?.iconName,
        amount: entry.value,
      );
    }).toList()..sort(
      (CategorySummary a, CategorySummary b) => b.amount.compareTo(a.amount),
    );
  }
}

/// Summary data for one category in the dashboard breakdown.
class CategorySummary {
  const CategorySummary({
    required this.categoryId,
    required this.name,
    required this.colorHex,
    required this.amount,
    this.iconName,
  });

  final String? categoryId;
  final String name;
  final String colorHex;
  final String? iconName;
  final double amount;
}
