// supabase_service.dart
// Supabase database configuration ebong initial state listening logic.
// Authentication and remote REST query operations centrally ekhon manage kora hobe.

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._(); // Private constructor

  static const String url = 'https://sdvriqxnddhunrpdrlma.supabase.co';
  static const String anonKey = 'sb_publishable_9r9h-36fKKjZ2F35kwkX8A__j9hnmlY';

  // --- Initializer function ---
  static Future<void> initialize({String? customUrl, String? customAnonKey}) async {
    await Supabase.initialize(
      url: customUrl ?? url,
      anonKey: customAnonKey ?? anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  // --- Supabase Client Instance ---
  static SupabaseClient get client => Supabase.instance.client;

  // --- Auth Session Shortcuts ---
  static User? get currentUser => client.auth.currentUser;
  static Session? get currentSession => client.auth.currentSession;
  static bool get isAuthenticated => currentUser != null;

  // --- Auth State Change Stream ---
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  // --- Safe Lightweight Cache Warming and Verification ---
  static Future<bool> warmTableCache(String tableName) async {
    try {
      await runWithRetry(() async {
        await client.from(tableName).select('id').limit(1);
      });
      return true;
    } on PostgrestException catch (e) {
      if (e.message.contains("Could not find the table") ||
          e.message.contains("does not exist") ||
          e.code == '42P01') {
        return false;
      }
      return true; // RLS error or other errors mean the table exists!
    } catch (_) {
      return false;
    }
  }

  // --- Generic Resilient Query Runner with Exponential Backoff ---
  static Future<T> runWithRetry<T>(
    Future<T> Function() queryBlock, {
    int maxRetries = 2,
    List<int> delaysMs = const [500, 1200],
  }) async {
    int attempts = 0;
    while (true) {
      try {
        return await queryBlock();
      } catch (e) {
        attempts++;
        if (attempts > maxRetries) {
          rethrow;
        }
        final delay = delaysMs[attempts - 1];
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }
}
