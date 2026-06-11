import 'package:flutter_project/models/onboarding_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OnboardingData.parseBalance', () {
    test('accepts decimal points and commas', () {
      expect(OnboardingData.parseBalance('123.45'), 123.45);
      expect(OnboardingData.parseBalance('123,45'), 123.45);
    });

    test('rejects empty, malformed, and negative balances', () {
      expect(OnboardingData.parseBalance(''), isNull);
      expect(OnboardingData.parseBalance('abc'), isNull);
      expect(OnboardingData.parseBalance('-1'), isNull);
    });
  });
}
