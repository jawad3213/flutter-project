import 'package:flutter/material.dart';

import '../controllers/calculator_controller.dart';
import '../core/design_system/app_design_system.dart';
import 'widgets/app_menu_button.dart';

class CalculatorView extends StatefulWidget {
  const CalculatorView({
    super.key,
    required this.currencyCode,
    this.initialValue,
  });

  final String currencyCode;
  final double? initialValue;

  @override
  State<CalculatorView> createState() => _CalculatorViewState();
}

class _CalculatorViewState extends State<CalculatorView> {
  late final CalculatorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CalculatorController(initialValue: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _CalculatorHeader(
              onBack: () => Navigator.of(context).pop(),
              onUseValue: () {
                final double? value = _controller.value;
                if (value != null) {
                  Navigator.of(context).pop(value.abs());
                }
              },
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (BuildContext context, Widget? child) {
                  return Column(
                    children: <Widget>[
                      Expanded(
                        child: _CalculatorDisplay(
                          history: _controller.history,
                          display: _controller.display,
                          currencyCode: widget.currencyCode,
                        ),
                      ),
                      _CalculatorKeypad(controller: _controller),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorHeader extends StatelessWidget {
  const _CalculatorHeader({required this.onBack, required this.onUseValue});

  final VoidCallback onBack;
  final VoidCallback onUseValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceHeader,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        children: <Widget>[
          AppBackIconButton(onPressed: onBack, color: AppColors.textPrimary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'Calculatrice',
              style: AppTextStyles.headline.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Utiliser le résultat',
            onPressed: onUseValue,
            icon: const Icon(
              Icons.check_rounded,
              color: AppColors.secondary,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatorDisplay extends StatelessWidget {
  const _CalculatorDisplay({
    required this.history,
    required this.display,
    required this.currencyCode,
  });

  final String history;
  final String display;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            history.isEmpty ? '0' : history,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.display.copyWith(
              color: AppColors.textPrimary.withValues(alpha: 0.55),
              fontSize: 32,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  display,
                  style: AppTextStyles.display.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 64,
                    fontWeight: FontWeight.w300,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    currencyCode,
                    style: AppTextStyles.headline.copyWith(
                      color: AppColors.secondary,
                      fontSize: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatorKeypad extends StatelessWidget {
  const _CalculatorKeypad({required this.controller});

  final CalculatorController controller;

  @override
  Widget build(BuildContext context) {
    final List<_CalculatorKey> keys = <_CalculatorKey>[
      _CalculatorKey('C', controller.clear, operator: true),
      _CalculatorKey('+/-', controller.toggleSign, operator: true),
      _CalculatorKey('%', controller.percent, operator: true),
      _CalculatorKey(
        '÷',
        () => controller.selectOperation(CalculatorOperation.divide),
        operator: true,
      ),
      _CalculatorKey('7', () => controller.inputDigit('7')),
      _CalculatorKey('8', () => controller.inputDigit('8')),
      _CalculatorKey('9', () => controller.inputDigit('9')),
      _CalculatorKey(
        '×',
        () => controller.selectOperation(CalculatorOperation.multiply),
        operator: true,
      ),
      _CalculatorKey('4', () => controller.inputDigit('4')),
      _CalculatorKey('5', () => controller.inputDigit('5')),
      _CalculatorKey('6', () => controller.inputDigit('6')),
      _CalculatorKey(
        '-',
        () => controller.selectOperation(CalculatorOperation.subtract),
        operator: true,
      ),
      _CalculatorKey('1', () => controller.inputDigit('1')),
      _CalculatorKey('2', () => controller.inputDigit('2')),
      _CalculatorKey('3', () => controller.inputDigit('3')),
      _CalculatorKey(
        '+',
        () => controller.selectOperation(CalculatorOperation.add),
        operator: true,
      ),
      _CalculatorKey(',', controller.inputDecimal),
      _CalculatorKey('0', () => controller.inputDigit('0')),
      _CalculatorKey(
        '',
        controller.backspace,
        operator: true,
        icon: Icons.backspace_outlined,
      ),
      _CalculatorKey('=', controller.equals, equals: true),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double spacing = 12;
          final double buttonSize = (constraints.maxWidth - (spacing * 3)) / 4;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: keys.map((_CalculatorKey key) {
              return SizedBox(
                width: buttonSize,
                height: buttonSize.clamp(58, 78).toDouble(),
                child: _CalculatorButton(calculatorKey: key),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({required this.calculatorKey});

  final _CalculatorKey calculatorKey;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: calculatorKey.equals
          ? AppColors.primaryContainer
          : AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: calculatorKey.onPressed,
        borderRadius: BorderRadius.circular(24),
        child: Center(
          child: calculatorKey.icon != null
              ? Icon(calculatorKey.icon, color: AppColors.secondary, size: 25)
              : Text(
                  calculatorKey.label,
                  style: TextStyle(
                    color: calculatorKey.equals
                        ? AppColors.onPrimaryContainer
                        : calculatorKey.operator
                        ? AppColors.secondary
                        : AppColors.textPrimary,
                    fontSize: calculatorKey.label.length > 1 ? 25 : 32,
                    fontWeight: FontWeight.w400,
                  ),
                ),
        ),
      ),
    );
  }
}

class _CalculatorKey {
  const _CalculatorKey(
    this.label,
    this.onPressed, {
    this.operator = false,
    this.equals = false,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final bool operator;
  final bool equals;
  final IconData? icon;
}
