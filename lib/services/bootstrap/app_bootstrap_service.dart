// app_bootstrap_service.dart
// Premium App Bootstrap Orchestrator for startup sequence and schema warming.
// Preloads sessions, registers local databases, warms tables, synchronizes sync queues, and fallback resolves guest users.

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../database/supabase_service.dart';
import '../cache/hive_service.dart';
import '../../../features/auth/services/profile_initializer.dart';
import '../../../features/auth/models/user_profile.dart';
import '../../../features/expenses/repositories/expense_repository.dart';
import '../../../features/fitness/repositories/fitness_repository.dart';

class AppBootstrapService {
  AppBootstrapService._();

  // --- Unified Bootstrapping Sequence ---
  static Future<UserProfile?> bootstrap() async {
    // 1. Initialize local cache and Hive database box adapters
    try {
      await HiveService.initialize();
    } catch (e) {
      debugPrint("Bootstrap Error (Hive Init): $e");
    }

    // 2. Preload cached profile for instantaneous loading
    UserProfile? cachedProfile;
    final cachedJson = HiveService.getProfile();
    if (cachedJson != null) {
      try {
        cachedProfile = UserProfile.fromJson(cachedJson);
      } catch (_) {
        // Bad cache parsing - handle gracefully
      }
    }

    // 3. Initialize Supabase services
    try {
      await SupabaseService.initialize();
    } catch (e) {
      debugPrint("Bootstrap Error (Supabase Init): $e. Operating in safe offline fallback mode.");
      return cachedProfile; // Return cached data immediately if offline
    }

    // 4. Preload and restore Auth Session
    try {
      final user = SupabaseService.currentUser;
      if (user != null) {
        // 5. Warm core tables in the background to speed up database queries
        _warmDatabaseCaches();

        // 6. Resiliently fetch and sync profile details
        final profile = await ProfileInitializer.initializeProfile(
          user.id,
          fullName: user.userMetadata?['full_name'] as String?,
        );

        // 7. Fire off pending background queue synchronization
        _triggerBackgroundSyncs();

        return profile;
      }
    } catch (e) {
      debugPrint("Bootstrap Error (Session restoration / Sync): $e");
      return cachedProfile;
    }

    return null; // Return null if no active session (routes to auth screens)
  }

  // --- Background Schema Warming (no blocking) ---
  static void _warmDatabaseCaches() {
    final coreTables = ['users_profile', 'expenses', 'workouts', 'water_logs'];
    for (final table in coreTables) {
      SupabaseService.warmTableCache(table).catchError((e) {
        debugPrint("Silent Table Cache Warming Failed for '$table': $e");
        return false;
      });
    }
  }

  // --- Background Pending Mutation Syncer ---
  static void _triggerBackgroundSyncs() async {
    try {
      // Sync offline expenses
      final expenseRepo = ExpenseRepository();
      await expenseRepo.syncOfflinePendingChanges();

      // Sync offline fitness/workout logs
      final fitnessRepo = FitnessRepository();
      await fitnessRepo.syncOfflinePendingChanges();
    } catch (e) {
      debugPrint("Silent Background Data Synchronization halted: $e");
    }
  }
}
