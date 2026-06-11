import 'package:flutter_project/core/guards/auth_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthGuard', () {
    test('protects private financial routes', () {
      expect(AuthGuard.requiresAuthentication('/dashboard'), isTrue);
      expect(AuthGuard.requiresAuthentication('/add-transaction'), isTrue);
      expect(AuthGuard.requiresAuthentication('/settings'), isTrue);
    });

    test('leaves authentication routes public', () {
      expect(AuthGuard.requiresAuthentication('/auth'), isFalse);
      expect(AuthGuard.requiresAuthentication('/login'), isFalse);
      expect(AuthGuard.requiresAuthentication('/signup'), isFalse);
      expect(AuthGuard.requiresAuthentication(null), isFalse);
    });

    test('allows onboarding routes before onboarding is completed', () {
      expect(AuthGuard.requiresCompletedOnboarding('/currency-setup'), isFalse);
      expect(
        AuthGuard.requiresCompletedOnboarding('/primary-balance'),
        isFalse,
      );
      expect(AuthGuard.requiresCompletedOnboarding('/dashboard'), isTrue);
    });
  });
}
