import 'package:flutter_project/controllers/calculator_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculatorController', () {
    test('adds decimal values', () {
      final CalculatorController controller = CalculatorController();

      controller.inputDigit('1');
      controller.inputDecimal();
      controller.inputDigit('5');
      controller.selectOperation(CalculatorOperation.add);
      controller.inputDigit('2');
      controller.equals();

      expect(controller.value, 3.5);
      expect(controller.display, '3.5');
    });

    test('supports chained operations', () {
      final CalculatorController controller = CalculatorController();

      controller.inputDigit('8');
      controller.selectOperation(CalculatorOperation.multiply);
      controller.inputDigit('5');
      controller.selectOperation(CalculatorOperation.subtract);
      controller.inputDigit('4');
      controller.equals();

      expect(controller.value, 36);
    });

    test('handles percent, sign, and backspace', () {
      final CalculatorController controller = CalculatorController();

      controller.inputDigit('2');
      controller.inputDigit('5');
      controller.percent();
      expect(controller.value, 0.25);

      controller.toggleSign();
      expect(controller.value, -0.25);

      controller.clear();
      controller.inputDigit('1');
      controller.inputDigit('2');
      controller.backspace();
      expect(controller.display, '1');
    });

    test('reports division by zero without returning a value', () {
      final CalculatorController controller = CalculatorController();

      controller.inputDigit('9');
      controller.selectOperation(CalculatorOperation.divide);
      controller.inputDigit('0');
      controller.equals();

      expect(controller.display, 'Erreur');
      expect(controller.value, isNull);
    });
  });
}
