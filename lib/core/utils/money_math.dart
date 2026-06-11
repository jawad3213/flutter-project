class MoneyMath {
  const MoneyMath._();

  static double normalize(num value) => (value * 100).round() / 100;

  static double add(num left, num right) => normalize(left + right);

  static double subtract(num left, num right) => normalize(left - right);
}
