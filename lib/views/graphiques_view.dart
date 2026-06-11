import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/graphiques_controller.dart';
import '../core/bootstrap/app_scope.dart';
import 'widgets/app_drawer.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';

class GraphiquesView extends StatefulWidget {
  const GraphiquesView({super.key});

  @override
  State<GraphiquesView> createState() => _GraphiquesViewState();
}

class _GraphiquesViewState extends State<GraphiquesView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    AppScope.of(context).graphiquesController.loadYear();
  }

  @override
  Widget build(BuildContext context) {
    final GraphiquesController controller = AppScope.of(
      context,
    ).graphiquesController;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(selectedItem: 'Graphiques'),
      backgroundColor: _GraphColors.background,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? child) {
            return Column(
              children: <Widget>[
                _GraphHeader(
                  controller: controller,
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                  onTransactionsTap: () =>
                      Navigator.of(context).pushNamed('/transactions'),
                ),
                Expanded(
                  child: controller.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: _GraphColors.mint,
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(10, 12, 10, 18),
                          child: _GraphPanel(controller: controller),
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

class _GraphHeader extends StatelessWidget {
  const _GraphHeader({
    required this.controller,
    required this.onMenuTap,
    required this.onTransactionsTap,
  });

  final GraphiquesController controller;
  final VoidCallback onMenuTap;
  final VoidCallback onTransactionsTap;

  @override
  Widget build(BuildContext context) {
    return RoundedTopHeader(
      title: 'Graphiques',
      leading: AppMenuButton(onPressed: onMenuTap, color: Colors.white),
      actions: <Widget>[
        IconButton(
          tooltip: 'Transactions',
          onPressed: onTransactionsTap,
          icon: const Icon(
            Icons.receipt_long_outlined,
            color: Colors.white,
            size: 21,
          ),
        ),
      ],
      bottom: _EntryFilterTabs(controller: controller),
    );
  }
}

class _EntryFilterTabs extends StatelessWidget {
  const _EntryFilterTabs({required this.controller});

  final GraphiquesController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _HeaderTab(
          label: 'GÉNÉRAL',
          selected: controller.entryFilter == GraphEntryFilter.general,
          onTap: () => controller.setEntryFilter(GraphEntryFilter.general),
        ),
        _HeaderTab(
          label: 'DÉPENSES',
          selected: controller.entryFilter == GraphEntryFilter.expenses,
          onTap: () => controller.setEntryFilter(GraphEntryFilter.expenses),
        ),
        _HeaderTab(
          label: 'REVENUS',
          selected: controller.entryFilter == GraphEntryFilter.income,
          onTap: () => controller.setEntryFilter(GraphEntryFilter.income),
        ),
      ],
    );
  }
}

class _HeaderTab extends StatelessWidget {
  const _HeaderTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 43,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? _GraphColors.mint : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? _GraphColors.headerText
                  : _GraphColors.headerMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _GraphPanel extends StatelessWidget {
  const _GraphPanel({required this.controller});

  final GraphiquesController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _GraphColors.panel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _GraphColors.panelBorder),
      ),
      child: Column(
        children: <Widget>[
          _GroupingTabs(controller: controller),
          Expanded(
            child: _BarChart(
              points: controller.points,
              filter: controller.entryFilter,
              year: controller.year,
            ),
          ),
          _YearNavigator(controller: controller),
        ],
      ),
    );
  }
}

class _GroupingTabs extends StatelessWidget {
  const _GroupingTabs({required this.controller});

  final GraphiquesController controller;

  @override
  Widget build(BuildContext context) {
    const List<(GraphGrouping, String)> items = <(GraphGrouping, String)>[
      (GraphGrouping.year, 'par année'),
      (GraphGrouping.month, 'par mois'),
      (GraphGrouping.week, 'par semaine'),
      (GraphGrouping.day, 'par jour'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 5, 6, 0),
      child: Row(
        children: items.map(((GraphGrouping, String) item) {
          final bool selected = controller.grouping == item.$1;
          return Expanded(
            child: InkWell(
              onTap: () => controller.setGrouping(item.$1),
              child: Container(
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? _GraphColors.mint : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  item.$2,
                  maxLines: 1,
                  style: TextStyle(
                    color: selected ? _GraphColors.mint : _GraphColors.text,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.points,
    required this.filter,
    required this.year,
  });

  final List<GraphPoint> points;
  final GraphEntryFilter filter;
  final int year;

  @override
  Widget build(BuildContext context) {
    final double maxValue = points.fold<double>(1, (
      double maximum,
      GraphPoint point,
    ) {
      final double value = filter == GraphEntryFilter.general
          ? point.expenses + point.income
          : filter == GraphEntryFilter.expenses
          ? point.expenses
          : point.income;
      return math.max(maximum, value);
    });
    final double minimumBarWidth = points.length > 60
        ? 16
        : points.length > 20
        ? 24
        : 38;
    final double chartWidth = math.max(
      MediaQuery.sizeOf(context).width - 42,
      points.length * minimumBarWidth,
    );

    return Semantics(
      label: 'Graphique financier pour $year',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: points.length > 20,
        child: SizedBox(
          width: chartWidth,
          child: CustomPaint(
            painter: _BarChartPainter(
              points: points,
              filter: filter,
              maxValue: maxValue,
            ),
          ),
        ),
      ),
    );
  }
}

class _YearNavigator extends StatelessWidget {
  const _YearNavigator({required this.controller});

  final GraphiquesController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Année précédente',
            onPressed: controller.previousYear,
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: _GraphColors.text,
              size: 19,
            ),
          ),
          Expanded(
            child: Text(
              '${controller.year}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _GraphColors.year,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Année suivante',
            onPressed: controller.nextYear,
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: _GraphColors.text,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.points,
    required this.filter,
    required this.maxValue,
  });

  final List<GraphPoint> points;
  final GraphEntryFilter filter;
  final double maxValue;

  @override
  void paint(Canvas canvas, Size size) {
    const double horizontalPadding = 12;
    const double labelHeight = 28;
    final double chartHeight = math.max(0, size.height - labelHeight);
    final Paint gridPaint = Paint()
      ..color = _GraphColors.grid
      ..strokeWidth = 1;
    for (int index = 1; index <= 3; index++) {
      final double y = chartHeight * index / 3;
      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(size.width - horizontalPadding, y),
        gridPaint,
      );
    }
    if (points.isEmpty) {
      return;
    }

    final double slotWidth =
        (size.width - horizontalPadding * 2) / points.length;
    final double barWidth = math.min(14, math.max(4, slotWidth * 0.42));
    final TextPainter labelPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    final int labelStep = points.length <= 12
        ? 1
        : points.length <= 60
        ? 4
        : 30;

    for (int index = 0; index < points.length; index++) {
      final GraphPoint point = points[index];
      final double x =
          horizontalPadding + slotWidth * index + (slotWidth - barWidth) / 2;
      final double expenseHeight =
          (point.expenses / maxValue).clamp(0, 1) * chartHeight;
      final double incomeHeight =
          (point.income / maxValue).clamp(0, 1) * chartHeight;

      if (filter == GraphEntryFilter.expenses) {
        _drawBar(
          canvas,
          x,
          chartHeight - expenseHeight,
          barWidth,
          expenseHeight,
          _GraphColors.expense,
        );
      } else if (filter == GraphEntryFilter.income) {
        _drawBar(
          canvas,
          x,
          chartHeight - incomeHeight,
          barWidth,
          incomeHeight,
          _GraphColors.income,
        );
      } else {
        final double totalHeight = expenseHeight + incomeHeight;
        _drawBar(
          canvas,
          x,
          chartHeight - expenseHeight,
          barWidth,
          expenseHeight,
          _GraphColors.expense,
        );
        _drawBar(
          canvas,
          x,
          chartHeight - totalHeight,
          barWidth,
          incomeHeight,
          _GraphColors.income,
        );
      }

      if (index % labelStep == 0 || index == points.length - 1) {
        labelPainter.text = TextSpan(
          text: point.label,
          style: const TextStyle(
            color: _GraphColors.label,
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        );
        labelPainter.layout(maxWidth: slotWidth * labelStep);
        labelPainter.paint(
          canvas,
          Offset(
            horizontalPadding +
                slotWidth * index +
                (slotWidth - labelPainter.width) / 2,
            chartHeight + 9,
          ),
        );
      }
    }
  }

  static void _drawBar(
    Canvas canvas,
    double x,
    double y,
    double width,
    double height,
    Color color,
  ) {
    if (height <= 0) {
      return;
    }
    canvas.drawRect(Rect.fromLTWH(x, y, width, height), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.filter != filter ||
        oldDelegate.maxValue != maxValue;
  }
}

class _GraphColors {
  const _GraphColors._();

  static const Color background = Color(0xFF172300);
  static const Color header = Color(0xFF285B43);
  static const Color headerText = Color(0xFFF0EFD8);
  static const Color headerMuted = Color(0xFF9FB3A0);
  static const Color panel = Color(0xFF2D3525);
  static const Color panelBorder = Color(0xFF3D4634);
  static const Color text = Color(0xFFC8CBB6);
  static const Color label = Color(0xFFD7D4A1);
  static const Color year = Color(0xFFF0E792);
  static const Color mint = Color(0xFF45C8A0);
  static const Color expense = Color(0xFFD94A87);
  static const Color income = Color(0xFF4DC2AD);
  static const Color grid = Color(0x173E4938);
}
