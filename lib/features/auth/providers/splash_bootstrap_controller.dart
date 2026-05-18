// splash_bootstrap_controller.dart
// Riverpod Controller managing app bootstrap and transition sequence.
// Orchestrates sequential startups, registers authentication states, and guarantees zero double-session fetching loops.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/bootstrap/app_initializer.dart';
import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/user_profile.dart';
import '../services/profile_initializer.dart';
import '../../expenses/repositories/expense_repository.dart';
import '../../fitness/repositories/fitness_repository.dart';
import 'auth_provider.dart';

enum SplashBootstrapStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  failed,
}

class SplashBootstrapNotifier extends StateNotifier<SplashBootstrapStatus> {
  final Ref _ref;

  SplashBootstrapNotifier(this._ref) : super(SplashBootstrapStatus.initial);

  // --- Run Resilient Initialization ---
  Future<void> runBootstrap() async {
    if (state == SplashBootstrapStatus.loading) return;
    state = SplashBootstrapStatus.loading;

    debugPrint("[BOOTSTRAP] runBootstrap started");
    final stopwatch = Stopwatch()..start();

    try {
      // 1. Initialize Flutter Bindings, dotenv, Hive, Supabase synchronously/blocking
      if (!AppInitializer.hasInitialized) {
        final initRes = await AppInitializer.initialize();
        if (!initRes.isSuccess) {
          debugPrint("[BOOTSTRAP] AppInitializer failed: ${initRes.errorMessage}");
          state = SplashBootstrapStatus.failed;
          return;
        }
      }
      debugPrint("[BOOTSTRAP] Supabase initialized");

      // 2. Restore session safely (Synchronous check of local preloaded session state)
      final user = SupabaseService.currentUser;
      if (user == null) {
        debugPrint("[BOOTSTRAP] Session restored: none found");
        
        // Ensure aesthetic minimal delay
        stopwatch.stop();
        final elapsed = stopwatch.elapsedMilliseconds;
        if (elapsed < 1500) {
          await Future.delayed(Duration(milliseconds: 1500 - elapsed));
        }

        debugPrint("[BOOTSTRAP] Navigation triggered: unauthenticated");
        _ref.read(authControllerProvider.notifier).setUnauthenticated();
        state = SplashBootstrapStatus.unauthenticated;
        return;
      }
      debugPrint("[BOOTSTRAP] Session restored: User ID ${user.id}");

      // 3. Local Cache Priority (Never timeout local cache reads)
      UserProfile? cachedProfile;
      try {
        final cachedJson = HiveService.getProfile();
        if (cachedJson != null) {
          cachedProfile = UserProfile.fromJson(cachedJson);
          debugPrint("[BOOTSTRAP] Local cache loaded: ${cachedProfile.fullName}");
        } else {
          debugPrint("[BOOTSTRAP] Local cache loaded: empty");
        }
      } catch (e) {
        debugPrint("[BOOTSTRAP] Error reading local cache: $e");
      }

      // 4. Fallback Default Profile (if cache is empty, construct instantly)
      if (cachedProfile == null) {
        cachedProfile = UserProfile(
          id: user.id,
          fullName: user.userMetadata?['full_name'] as String? ?? 'FitCache User',
          avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
          dailyWaterTargetMl: 3000,
          weeklyWorkoutTargetDays: 5,
          createdAt: DateTime.now(),
        );
        debugPrint("[BOOTSTRAP] Local cache fallback: default profile created");
      }

      // Ensure aesthetic minimal delay
      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;
      if (elapsed < 1500) {
        await Future.delayed(Duration(milliseconds: 1500 - elapsed));
      }

      // 5. Instantly Route and Trigger Navigation (Aesthetic load within 1-2 sec)
      _ref.read(authControllerProvider.notifier).setAuthenticatedProfile(cachedProfile);
      debugPrint("[BOOTSTRAP] Navigation triggered: authenticated");
      state = SplashBootstrapStatus.authenticated;

      // 6. Fire off background sync in isolated async context
      _runBackgroundSync(user.id, user.userMetadata?['full_name'] as String?);

    } catch (e, stack) {
      debugPrint("[BOOTSTRAP] Critical Failure: $e\n$stack");
      
      // Ensure aesthetic minimal delay on error fallback as well
      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;
      if (elapsed < 1500) {
        await Future.delayed(Duration(milliseconds: 1500 - elapsed));
      }

      _ref.read(authControllerProvider.notifier).setUnauthenticated();
      state = SplashBootstrapStatus.failed;
    }
  }

  // --- Background Task Isolation ---
  void _runBackgroundSync(String userId, String? fullName) {
    Future(() async {
      debugPrint("[BOOTSTRAP] Background sync started");

      // 1. Fetch Remote Profile / Background Repair (wrapped in 4-second timeout limit)
      try {
        final remoteProfile = await ProfileInitializer.initializeProfile(
          userId,
          fullName: fullName,
        ).timeout(
          const Duration(seconds: 4),
          onTimeout: () {
            debugPrint("[BOOTSTRAP] Background Sync Timeout: profile fetch took too long.");
            throw TimeoutException("Profile fetch timed out.");
          },
        );

        _ref.read(authControllerProvider.notifier).updateProfileStateSilently(remoteProfile);
        debugPrint("[BOOTSTRAP] Background Sync: Profile refreshed and saved successfully.");
      } catch (e) {
        debugPrint("[BOOTSTRAP] Background Sync Warning (Profile fetch/repair failed): $e");
      }

      // 2. Database Schema Cache Warming (non-blocking)
      try {
        final coreTables = ['users_profile', 'expenses', 'workouts', 'water_logs'];
        for (final table in coreTables) {
          SupabaseService.warmTableCache(table).catchError((e) {
            debugPrint("[BOOTSTRAP] Background Cache Warming Warning for '$table': $e");
            return false;
          });
        }
      } catch (e) {
        debugPrint("[BOOTSTRAP] Background Cache Warming Error: $e");
      }

      // 3. Offline Pending Mutations Sync (non-blocking)
      try {
        final expenseRepo = ExpenseRepository();
        await expenseRepo.syncOfflinePendingChanges();

        final fitnessRepo = FitnessRepository();
        await fitnessRepo.syncOfflinePendingChanges();
        debugPrint("[BOOTSTRAP] Background Sync completed successfully.");
      } catch (e) {
        debugPrint("[BOOTSTRAP] Background Sync Warning (Offline sync failed): $e");
      }
    });
  }
}

// --- Provider Hook ---
final splashBootstrapProvider = StateNotifierProvider<SplashBootstrapNotifier, SplashBootstrapStatus>((ref) {
  return SplashBootstrapNotifier(ref);
});
