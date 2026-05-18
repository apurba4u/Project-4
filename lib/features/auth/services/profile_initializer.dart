// profile_initializer.dart
// Premium Profile initialization manager designed for offline-first resilience.
// Validates, fetches, repairs missing rows, prevents race duplicates, and handles cache synchronization.

import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/user_profile.dart';

class ProfileInitializer {
  ProfileInitializer._();

  // --- Safe Profile Initialization & Sync Flow ---
  static Future<UserProfile> initializeProfile(String userId, {String? fullName}) async {
    // 1. Safe Check: Load cached local profile first for instant load
    final cached = HiveService.getProfile();
    UserProfile? localProfile;
    if (cached != null) {
      try {
        localProfile = UserProfile.fromJson(cached);
      } catch (_) {
        // Bad cache format - ignore and proceed
      }
    }

    // 2. Safe Check: Warm schema cache and verify table is ready
    final tableExists = await SupabaseService.warmTableCache('users_profile');
    if (!tableExists) {
      // Table doesn't exist yet / cache not warmed. Safe fallback to local cache or local default.
      if (localProfile != null) return localProfile;
      final localDefault = _createLocalDefault(userId, fullName);
      await HiveService.saveProfile(localDefault.toJson());
      return localDefault;
    }

    // 3. Attempt Remote Fetch with Exponential Retries
    UserProfile? remoteProfile;
    try {
      final response = await SupabaseService.runWithRetry(() async {
        return await SupabaseService.client
            .from('users_profile')
            .select()
            .eq('id', userId)
            .maybeSingle();
      });

      if (response != null) {
        remoteProfile = UserProfile.fromJson(response);
      }
    } catch (_) {
      // Remote fetch failed (e.g. offline). Fallback immediately without blocking.
      if (localProfile != null) return localProfile;
    }

    // 4. Create and Repair Profile if missing in database
    if (remoteProfile == null) {
      final defaultProfile = localProfile ?? _createLocalDefault(userId, fullName);
      try {
        final inserted = await SupabaseService.runWithRetry(() async {
          // Prevent duplicates by checking if the row was created in parallel (e.g., by db triggers)
          final check = await SupabaseService.client
              .from('users_profile')
              .select('id')
              .eq('id', userId)
              .maybeSingle();
          
          if (check != null) {
            // Already created, simply fetch the full profile
            final existing = await SupabaseService.client
                .from('users_profile')
                .select()
                .eq('id', userId)
                .single();
            return existing;
          }

          // Insert new default row explicitly
          return await SupabaseService.client
              .from('users_profile')
              .insert(defaultProfile.toJson())
              .select()
              .single();
        });
        
        remoteProfile = UserProfile.fromJson(inserted);
      } catch (_) {
        // If creation fails due to permissions or offline, fall back to our default constructed model
        remoteProfile = defaultProfile;
      }
    }

    // 5. Update local cache with latest synced model
    await HiveService.saveProfile(remoteProfile.toJson());
    return remoteProfile;
  }

  // --- Constructor Helper for clean local defaults ---
  static UserProfile _createLocalDefault(String userId, String? fullName) {
    return UserProfile(
      id: userId,
      fullName: fullName ?? 'FitCache User',
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
      dailyWaterTargetMl: 3000,
      weeklyWorkoutTargetDays: 5,
      createdAt: DateTime.now(),
    );
  }
}
