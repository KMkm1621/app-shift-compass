import 'package:supabase_flutter/supabase_flutter.dart';

/// Public URL + anon key from FlutterGo (`.env` / `--dart-define`).
Future<void> bootstrapSupabase() async {
  const url = String.fromEnvironment('SUPABASE_URL');
  const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isEmpty || anonKey.isEmpty) {
    return;
  }
  await Supabase.initialize(url: url, publishableKey: anonKey);
}
