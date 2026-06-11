class AuthGuard {
  const AuthGuard._();

  static const Set<String> protectedRoutes = <String>{
    '/accounts',
    '/add-account',
    '/add-category-picker',
    '/add-transaction',
    '/dashboard',
    '/disable-ads',
    '/graphiques',
    '/menu',
    '/categories',
    '/rappels',
    '/settings',
    '/transactions',
    '/currency-setup',
    '/primary-balance',
  };

  static bool requiresAuthentication(String? routeName) {
    return routeName != null && protectedRoutes.contains(routeName);
  }

  static bool requiresCompletedOnboarding(String? routeName) {
    return requiresAuthentication(routeName) &&
        routeName != '/currency-setup' &&
        routeName != '/primary-balance';
  }
}
