import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/core/config/app_environment.dart'; // Adjust import if needed

void main() {
  testWidgets('Test Supabase Queries', (WidgetTester tester) async {
    await Supabase.initialize(
      url: AppEnvironment.supabaseUrl,
      publishableKey: AppEnvironment.supabasePublishableKey,
    );
    
    final client = Supabase.instance.client;
    
    try {
      print('Testing accounts...');
      final accounts = await client.from('accounts').select('id, is_primary').limit(1);
      print('Accounts success: $accounts');
    } catch (e) {
      print('Accounts error: $e');
    }

    try {
      print('Testing profiles...');
      final profiles = await client.from('profiles').select('id, onboarding_completed').limit(1);
      print('Profiles success: $profiles');
    } catch (e) {
      print('Profiles error: $e');
    }
  });
}
