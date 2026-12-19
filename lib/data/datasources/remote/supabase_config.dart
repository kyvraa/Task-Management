import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase client configuration from --dart-define values.
///
/// Build/run with:
/// `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
/// The anon/publishable key is safe in the client because RLS guards data.
/// The service-role key must never ship in the app.
abstract final class SupabaseConfig {
  /// Project URL, empty when not configured yet.
  static const String url = String.fromEnvironment('SUPABASE_URL');

  /// Publishable/anon key, empty when not configured yet.
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Whether both values were provided at build time.
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /// Initializes Supabase when configured; no-op otherwise so guest mode and
  /// the current build keep working before the project exists.
  static Future<bool> initialize() async {
    if (!isConfigured) return false;
    await Supabase.initialize(url: url, publishableKey: anonKey);
    return true;
  }

  /// Shared client; only valid after [initialize] returned true.
  static SupabaseClient get client => Supabase.instance.client;
}
