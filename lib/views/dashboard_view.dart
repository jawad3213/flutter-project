import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/dashboard_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import 'widgets/app_drawer.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    AppScope.of(context).dashboardController.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = AppScope.of(
      context,
    ).dashboardController;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(selectedItem: 'Accueil'),
      backgroundColor: _DashboardColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/add-transaction'),
        backgroundColor: _DashboardColors.action,
        foregroundColor: const Color(0xFF28240E),
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 32),
      ),
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? child) {
            return Column(
              children: <Widget>[
                _DashboardHeader(
                  controller: controller,
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(
                  child: controller.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: _DashboardColors.mint,
                          ),
                        )
                      : RefreshIndicator(
                          color: _DashboardColors.mint,
                          onRefresh: controller.initialize,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 96),
                            children: <Widget>[
                              _AnalyticsCard(controller: controller),
                              const SizedBox(height: 7),
                              _CategoryList(controller: controller),
                            ],
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.controller, required this.onMenuTap});

  final DashboardController controller;
  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    return RoundedTopHeader(
      title: '', // Custom title handled in actions
      leading: AppMenuButton(onPressed: onMenuTap, color: Colors.white),
      actions: <Widget>[
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.savings_outlined,
                    size: 18,
                    color: Colors.white70,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Total',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 3),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: Colors.white70,
                  ),
                ],
              ),
              Text(
                controller.balanceSummary.compactLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Transactions',
          onPressed: () => Navigator.of(context).pushNamed('/transactions'),
          icon: const Icon(
            Icons.receipt_long_outlined,
            color: Colors.white,
            size: 22,
          ),
        ),
      ],
      bottom: _EntryTypeTabs(controller: controller),
    );
  }
}

class _EntryTypeTabs extends StatelessWidget {
  const _EntryTypeTabs({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _EntryTypeTab(
            label: 'DEPENSES',
            selected: controller.showingExpenses,
            onTap: () => controller.setEntryType('expense'),
          ),
        ),
        Expanded(
          child: _EntryTypeTab(
            label: 'REVENUS',
            selected: !controller.showingExpenses,
            onTap: () => controller.setEntryType('income'),
          ),
        ),
      ],
    );
  }
}

class _EntryTypeTab extends StatelessWidget {
  const _EntryTypeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? _DashboardColors.mint : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? _DashboardColors.headerText
                  : _DashboardColors.muted,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
      decoration: const BoxDecoration(
        color: _DashboardColors.panel,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Column(
        children: <Widget>[
          _PeriodSelector(controller: controller),
          const SizedBox(height: 6),
          _DateNavigator(controller: controller),
          const SizedBox(height: 8),
          _DonutChart(controller: controller),
        ],
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    const List<(String, String)> periods = <(String, String)>[
      ('Jour', 'Jour'),
      ('Semaine', 'Semaine'),
      ('Mois', 'Mois'),
      ('Annee', 'Année'),
      ('Periode', 'Période'),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: periods.map(((String, String) period) {
        final bool selected = controller.periodLabel == period.$1;
        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: period.$1 == 'Periode'
              ? () => _chooseCustomPeriod(context)
              : () => controller.setPeriod(period.$1),
          child: Container(
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? _DashboardColors.mint : Colors.transparent,
                  width: 2.5,
                ),
              ),
            ),
            child: Text(
              period.$2,
              style: TextStyle(
                color: selected
                    ? _DashboardColors.mint
                    : _DashboardColors.muted,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _chooseCustomPeriod(BuildContext context) async {
    final DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: controller.periodStart,
        end: controller.periodEnd.subtract(const Duration(days: 1)),
      ),
    );
    if (range != null) {
      controller.setCustomPeriod(range.start, range.end);
    }
  }
}

class _DateNavigator extends StatelessWidget {
  const _DateNavigator({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            tooltip: 'Periode precedente',
            onPressed: controller.previousPeriod,
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: _DashboardColors.muted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            _formatRange(controller.periodStart, controller.periodEnd),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _DashboardColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            tooltip: 'Periode suivante',
            onPressed: controller.nextPeriod,
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: _DashboardColors.muted,
            ),
          ),
        ),
      ],
    );
  }

  static String _formatRange(DateTime start, DateTime exclusiveEnd) {
    final DateTime end = exclusiveEnd.subtract(const Duration(days: 1));
    const List<String> months = <String>[
      'janv.',
      'févr.',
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
    if (start.year == end.year && start.month == end.month) {
      if (start.day == end.day) {
        return '${start.day} ${months[start.month - 1]} ${start.year}';
      }
      return '${start.day} - ${end.day} ${months[end.month - 1]}';
    }
    return '${start.day} ${months[start.month - 1]} - '
        '${end.day} ${months[end.month - 1]}';
  }
}

class _DonutChart extends StatelessWidget {
  const _DonutChart({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final Color accent = controller.showingExpenses
        ? _DashboardColors.expense
        : _DashboardColors.income;
    return Semantics(
      label:
          '${controller.showingExpenses ? 'Depenses' : 'Revenus'}: '
          '${_formatAmount(controller.selectedPeriodTotal)} '
          '${controller.currencyCode}',
      child: SizedBox(
        width: 190,
        height: 190,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            CustomPaint(
              size: const Size.square(190),
              painter: _DonutPainter(
                values: controller.selectedCategoryBreakdown
                    .map((CategorySummary item) => item.amount)
                    .toList(),
                accent: accent,
              ),
            ),
            Container(
              width: 112,
              height: 112,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _DashboardColors.dashedRing,
                  width: 1.5,
                ),
              ),
              child: Text(
                '${_formatAmount(controller.selectedPeriodTotal)} '
                '${controller.currencyCode}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _DashboardColors.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  const _CategoryList({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final List<CategorySummary> categories =
        controller.selectedCategoryBreakdown;
    if (categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: _DashboardColors.panel,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          controller.showingExpenses
              ? 'Aucune dépense pour cette période.'
              : 'Aucun revenu pour cette période.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: _DashboardColors.muted, fontSize: 13),
        ),
      );
    }

    final double total = controller.selectedPeriodTotal;
    final Color accent = controller.showingExpenses
        ? _DashboardColors.expense
        : _DashboardColors.income;
    return Column(
      children: categories.map((CategorySummary category) {
        final double ratio = total <= 0 ? 0 : category.amount / total;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _CategoryRow(
            category: category,
            currencyCode: controller.currencyCode,
            ratio: ratio,
            accent: accent,
          ),
        );
      }).toList(),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.currencyCode,
    required this.ratio,
    required this.accent,
  });

  final CategorySummary category;
  final String currencyCode;
  final double ratio;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      decoration: BoxDecoration(
        color: _DashboardColors.panel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _DashboardColors.cardBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.88),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: Icon(
                  _categoryIcon(category.iconName),
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  category.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _DashboardColors.primaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${(ratio * 100).toStringAsFixed(0)} %',
                style: const TextStyle(
                  color: _DashboardColors.muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '${_formatAmount(category.amount)} $currencyCode',
                style: const TextStyle(
                  color: _DashboardColors.primaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 5,
              child: LinearProgressIndicator(
                value: ratio.clamp(0, 1),
                color: accent,
                backgroundColor: _DashboardColors.barTrack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.values, required this.accent});

  final List<double> values;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 25;
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - strokeWidth) / 2;
    final Rect bounds = Rect.fromCircle(center: center, radius: radius);
    final Paint track = Paint()
      ..color = _DashboardColors.chartTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    final double total = values.fold<double>(
      0,
      (double sum, double value) => sum + value,
    );
    if (total <= 0) {
      return;
    }

    double start = -math.pi / 2;
    for (int index = 0; index < values.length; index++) {
      final double sweep = (values[index] / total) * math.pi * 2;
      final double shade = values.length <= 1
          ? 0
          : (index / (values.length - 1)) * 0.32;
      final Paint segment = Paint()
        ..color = Color.lerp(accent, Colors.white, shade)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(bounds, start, sweep, false, segment);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.accent != accent;
  }
}

IconData _categoryIcon(String? iconName) {
  return switch (iconName) {
    'restaurant' => Icons.restaurant_rounded,
    'directions_car' => Icons.directions_car_rounded,
    'home' => Icons.home_rounded,
    'sports_esports' => Icons.sports_esports_rounded,
    'favorite' => Icons.favorite_rounded,
    'shopping_bag' => Icons.shopping_bag_rounded,
    'school' => Icons.school_rounded,
    'receipt_long' => Icons.receipt_long_rounded,
    'account_balance' => Icons.account_balance_rounded,
    'computer' => Icons.computer_rounded,
    'card_giftcard' => Icons.card_giftcard_rounded,
    'trending_up' => Icons.trending_up_rounded,
    _ => Icons.category_rounded,
  };
}

String _formatAmount(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}

class _DashboardColors {
  const _DashboardColors._();

  static const Color background = Color(0xFF172300);
  static const Color header = Color(0xFF285B43);
  static const Color headerText = Color(0xFFD7E4D6);
  static const Color panel = Color(0xFF303229);
  static const Color primaryText = Color(0xFFE0E2D7);
  static const Color muted = Color(0xFFA4A99B);
  static const Color mint = Color(0xFF43C69A);
  static const Color expense = Color(0xFFD83F83);
  static const Color income = Color(0xFF44C697);
  static const Color action = Color(0xFFFFC52F);
  static const Color chartTrack = Color(0xFF45483D);
  static const Color dashedRing = Color(0xFF55594D);
  static const Color barTrack = Color(0xFF44483C);
  static const Color cardBorder = Color(0xFF464A3E);
}
