class AppEnvironment {
  const AppEnvironment._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ztfccfddnrvtoyvrbjrn.supabase.co',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_W1zNqXjax5RTLqX6NnMfUg_KK7MvDEq',
  );

  static const String authCallbackUrlHostname = String.fromEnvironment(
    'SUPABASE_AUTH_CALLBACK_HOST',
    defaultValue: 'login-callback',
  );

  static const String authCallbackScheme = String.fromEnvironment(
    'SUPABASE_AUTH_CALLBACK_SCHEME',
    defaultValue: 'financialnurturing',
  );

  static const String appDisplayName = String.fromEnvironment(
    'APP_DISPLAY_NAME',
    defaultValue: 'Financial Nurturing',
  );

  static String get mobileAuthCallbackUrl =>
      '$authCallbackScheme://$authCallbackUrlHostname';
}
