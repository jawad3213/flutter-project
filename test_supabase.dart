import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

// Copy values from AppEnvironment if needed, but I can read them from lib/core/config/app_environment.dart
import 'lib/core/config/app_environment.dart';

void main() async {
  print('Initializing Supabase...');
  await Supabase.initialize(
    url: AppEnvironment.supabaseUrl,
    publishableKey: AppEnvironment.supabasePublishableKey,
  );
  
  final client = Supabase.instance.client;
  print('Supabase initialized.');
  
  // We cannot easily sign in without credentials.
  // But maybe we can try to fetch the table schema or check what columns exist.
  // We can just try to query accounts without auth and see if we get an RLS error or a column error.
  
  try {
    print('Testing query to accounts table...');
    final response = await client.from('accounts').select('id, is_primary').limit(1);
    print('Success! Data: $response');
  } catch (e, stack) {
    print('Error querying accounts: $e');
  }

  try {
    print('Testing query to profiles table...');
    final response = await client.from('profiles').select('id, onboarding_completed').limit(1);
    print('Success! Data: $response');
  } catch (e, stack) {
    print('Error querying profiles: $e');
  }

  exit(0);
}
