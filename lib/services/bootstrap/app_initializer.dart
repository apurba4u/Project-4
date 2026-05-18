// app_initializer.dart
// Premium startup orchestrator designed to safely initialize application resources.
// Responsibilities: dotEnv loading, Hive local cache database, Supabase engine, and SharedPreferences.

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/supabase_service.dart';
import '../cache/hive_service.dart';

class AppInitializer {
  AppInitializer._();

  static bool _hasInitialized = false;
  static bool get hasInitialized => _hasInitialized;

  // --- Resilient Synchronous/Asynchronous Bootstrapping Sequence ---
  static Future<InitializationResult> initialize() async {
    if (_hasInitialized) {
      return InitializationResult.success();
    }

    try {
      // 1. Load Environment Configuration
      try {
        await dotenv.load(fileName: ".env");
        debugPrint("Initializer: .env loaded successfully.");
      } catch (e) {
        debugPrint("Initializer Warning (dotenv): $e. Using static fallback configuration.");
      }

      // 2. Initialize local Hive cache box adapters
      try {
        await HiveService.initialize();
        debugPrint("Initializer: Hive initialized successfully.");
      } catch (e) {
        debugPrint("Initializer Error (Hive): $e");
        return InitializationResult.failure("Local caching database failed to initialize: $e");
      }

      // 3. Initialize Supabase Database Clusters
      try {
        // Read keys from dotenv if available, else fallback to SupabaseService constants
        final url = dotenv.env['SUPABASE_URL'];
        final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

        // Directly call Supabase initialize with potential environment variables
        await SupabaseService.initialize(
          customUrl: url,
          customAnonKey: anonKey,
        );
        debugPrint("Initializer: Supabase connected successfully.");
      } catch (e) {
        debugPrint("Initializer Error (Supabase): $e");
        return InitializationResult.failure("Database network connection failed: $e");
      }

      // 4. Initialize Shared Preferences instance cache
      try {
        await SharedPreferences.getInstance();
        debugPrint("Initializer: SharedPreferences warmed up.");
      } catch (e) {
        debugPrint("Initializer Warning (SharedPreferences): $e");
      }

      _hasInitialized = true;
      return InitializationResult.success();
    } catch (e) {
      debugPrint("Initializer Critical Failure: $e");
      return InitializationResult.failure("Unexpected critical error: $e");
    }
  }
}

class InitializationResult {
  final bool isSuccess;
  final String? errorMessage;

  InitializationResult._({required this.isSuccess, this.errorMessage});

  factory InitializationResult.success() => InitializationResult._(isSuccess: true);
  factory InitializationResult.failure(String message) => InitializationResult._(isSuccess: false, errorMessage: message);
}
