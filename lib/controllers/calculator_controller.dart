import 'package:flutter/foundation.dart';

enum CalculatorOperation { add, subtract, multiply, divide }

class CalculatorController extends ChangeNotifier {
  CalculatorController({double? initialValue}) {
    if (initialValue != null && initialValue.isFinite) {
      _display = _format(initialValue);
    }
  }

  String _display = '0';
  String get display => _display;

  String _history = '';
  String get history => _history;

  double? _storedValue;
  CalculatorOperation? _operation;
  bool _replaceDisplay = false;
  bool _hasError = false;

  double? get value {
    if (_hasError) {
      return null;
    }
    return double.tryParse(_display);
  }

  void inputDigit(String digit) {
    if (digit.length != 1 || !RegExp(r'^\d$').hasMatch(digit)) {
      return;
    }
    _resetAfterError();
    if (_replaceDisplay || _display == '0') {
      _display = digit;
      _replaceDisplay = false;
    } else if (_display.length < 15) {
      _display += digit;
    }
    notifyListeners();
  }

  void inputDecimal() {
    _resetAfterError();
    if (_replaceDisplay) {
      _display = '0.';
      _replaceDisplay = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
    notifyListeners();
  }

  void clear() {
    _display = '0';
    _history = '';
    _storedValue = null;
    _operation = null;
    _replaceDisplay = false;
    _hasError = false;
    notifyListeners();
  }

  void toggleSign() {
    _resetAfterError();
    final double current = double.tryParse(_display) ?? 0;
    _display = _format(-current);
    notifyListeners();
  }

  void percent() {
    _resetAfterError();
    final double current = double.tryParse(_display) ?? 0;
    _display = _format(current / 100);
    notifyListeners();
  }

  void backspace() {
    if (_hasError || _replaceDisplay) {
      clear();
      return;
    }
    if (_display.length <= 1 ||
        (_display.startsWith('-') && _display.length == 2)) {
      _display = '0';
    } else {
      _display = _display.substring(0, _display.length - 1);
    }
    notifyListeners();
  }

  void selectOperation(CalculatorOperation operation) {
    _resetAfterError();
    final double current = double.tryParse(_display) ?? 0;
    if (_operation != null && !_replaceDisplay) {
      final double? result = _calculate(
        _storedValue ?? 0,
        current,
        _operation!,
      );
      if (result == null) {
        _showError();
        return;
      }
      _display = _format(result);
      _storedValue = result;
    } else {
      _storedValue = current;
    }
    _operation = operation;
    _history = '${_format(_storedValue!)} ${_symbol(operation)}';
    _replaceDisplay = true;
    notifyListeners();
  }

  void equals() {
    if (_operation == null || _storedValue == null || _hasError) {
      return;
    }
    final double right = double.tryParse(_display) ?? 0;
    final double left = _storedValue!;
    final CalculatorOperation operation = _operation!;
    final double? result = _calculate(left, right, operation);
    if (result == null) {
      _showError();
      return;
    }
    _history = '${_format(left)} ${_symbol(operation)} ${_format(right)} =';
    _display = _format(result);
    _storedValue = null;
    _operation = null;
    _replaceDisplay = true;
    notifyListeners();
  }

  void _resetAfterError() {
    if (!_hasError) {
      return;
    }
    _display = '0';
    _history = '';
    _storedValue = null;
    _operation = null;
    _replaceDisplay = false;
    _hasError = false;
  }

  void _showError() {
    _display = 'Erreur';
    _history = '';
    _storedValue = null;
    _operation = null;
    _replaceDisplay = true;
    _hasError = true;
    notifyListeners();
  }

  static double? _calculate(
    double left,
    double right,
    CalculatorOperation operation,
  ) {
    final double result = switch (operation) {
      CalculatorOperation.add => left + right,
      CalculatorOperation.subtract => left - right,
      CalculatorOperation.multiply => left * right,
      CalculatorOperation.divide => right == 0 ? double.nan : left / right,
    };
    return result.isFinite ? result : null;
  }

  static String _symbol(CalculatorOperation operation) {
    return switch (operation) {
      CalculatorOperation.add => '+',
      CalculatorOperation.subtract => '-',
      CalculatorOperation.multiply => '×',
      CalculatorOperation.divide => '÷',
    };
  }

  static String _format(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}
