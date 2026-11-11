import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuration for Supabase backend.
///
/// Replace [supabaseUrl] and [supabaseAnonKey] with your project credentials
/// found in your Supabase Dashboard under Project Settings -> API.
class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://YOUR_PROJECT_ID.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'YOUR_SUPABASE_ANON_KEY',
  );

  /// Checks whether live Supabase credentials have been configured.
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty &&
        supabaseAnonKey.isNotEmpty &&
        !supabaseUrl.contains('YOUR_PROJECT_ID') &&
        !supabaseAnonKey.contains('YOUR_SUPABASE_ANON_KEY');
  }

  /// Initializes the Supabase client safely.
  /// If credentials are default/empty, it logs a warning without crashing.
  static Future<bool> initialize() async {
    if (!isConfigured) {
      debugPrint(
        '⚠️ SupabaseConfig: Credentials not set. Running in Local Storage/Mock mode. '
        'Provide SUPABASE_URL and SUPABASE_ANON_KEY to connect to live Supabase.',
      );
      return false;
    }

    try {
      await Supabase.initialize(
        url: supabaseUrl,
        // ignore: deprecated_member_use
        anonKey: supabaseAnonKey,
      );
      debugPrint('✅ Supabase initialized successfully.');
      return true;
    } catch (e) {
      debugPrint('❌ Supabase initialization error: $e');
      return false;
    }
  }

  /// Convenience accessor for the Supabase instance.
  static SupabaseClient? get client {
    if (!isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
