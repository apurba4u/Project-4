// auth_repository.dart
// Resilient Authentication Gateway handling sign-up, sign-in, and profile operations.
// Integrates transactional retries, offline fallback caching, and prevents table schema cache blocks.

import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/user_profile.dart';
import '../services/profile_initializer.dart';

class AuthRepository {
  sb.SupabaseClient get _client => SupabaseService.client;

  // --- Sign Up a New User (Transactional Flow) ---
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // 1. Sign up inside Supabase Auth
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );

      final user = response.user;
      if (user == null) {
        throw Exception("Registration returned no user data.");
      }

      // 2. Transactionally initialize and repair/insert the database profile row instantly
      final profile = await ProfileInitializer.initializeProfile(
        user.id,
        fullName: fullName,
      );

      return profile;
    } catch (e) {
      rethrow;
    }
  }

  // --- Sign In Existing User ---
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception("Invalid credentials or session.");
      }

      // 3. Fetch profile from database resiliently
      return await fetchAndCacheUserProfile(user.id);
    } catch (e) {
      rethrow;
    }
  }

  // --- Sign Out ---
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      await HiveService.clearAll(); // Clean Hive cache completely
    } catch (e) {
      rethrow;
    }
  }

  // --- Send Password Reset Email ---
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'com.fitcache.fitcache://reset-password',
      );
    } catch (e) {
      rethrow;
    }
  }

  // --- Reset Password ---
  Future<void> resetPassword(String newPassword) async {
    try {
      await _client.auth.updateUser(
        sb.UserAttributes(password: newPassword),
      );
    } catch (e) {
      rethrow;
    }
  }

  // --- Resiliently Retrieve and Cache Profile Details ---
  Future<UserProfile> fetchAndCacheUserProfile(String userId) async {
    // Delegates to ProfileInitializer which handles table warming checks, fetches with exponential retries, and offline caching.
    return await ProfileInitializer.initializeProfile(userId);
  }

  // --- Update Profile Metadata ---
  Future<UserProfile> updateProfile(UserProfile updatedProfile) async {
    try {
      // Perform update query inside Supabase with safe retries
      final response = await SupabaseService.runWithRetry(() async {
        return await _client
            .from('users_profile')
            .update(updatedProfile.toJson())
            .eq('id', updatedProfile.id)
            .select()
            .single();
      });

      final profile = UserProfile.fromJson(response);
      await HiveService.saveProfile(profile.toJson());
      return profile;
    } catch (_) {
      // Offline fallback: save changes locally in Hive box and queue transaction
      await HiveService.saveProfile(updatedProfile.toJson());
      await HiveService.queuePendingSync('update_profile', updatedProfile.toJson());
      return updatedProfile;
    }
  }
}
