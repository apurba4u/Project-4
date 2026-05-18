// auth_provider.dart
// Central authentication Riverpod Controller managing login, signup, session caching, and state transitions.
// Engineered to completely eliminate startup query loops and prevent redundant backend calls.

import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../repositories/auth_repository.dart';
import '../models/user_profile.dart';
import '../../../services/database/supabase_service.dart';

part 'auth_provider.g.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final UserProfile? userProfile;
  final String? errorMessage;

  AuthState({
    required this.status,
    this.userProfile,
    this.errorMessage,
  });

  factory AuthState.initial() => AuthState(status: AuthStatus.initial);

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? userProfile,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      userProfile: userProfile ?? this.userProfile,
      errorMessage: errorMessage, // Reset error if not provided
    );
  }
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  late final AuthRepository _repository;

  @override
  AuthState build() {
    _repository = AuthRepository();
    // Sessions are warmed and loaded via AppBootstrapService / SplashBootstrapNotifier at launch.
    return AuthState.initial();
  }

  // --- External Setters triggered by Bootstrap/Splash Controllers ---
  void setAuthenticatedProfile(UserProfile profile) {
    state = AuthState(status: AuthStatus.authenticated, userProfile: profile);
  }

  void updateProfileStateSilently(UserProfile profile) {
    if (state.status == AuthStatus.authenticated) {
      state = state.copyWith(userProfile: profile);
    }
  }

  void setUnauthenticated() {
    state = AuthState(status: AuthStatus.unauthenticated);
  }

  // --- Sign In Action ---
  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final profile = await _repository.signIn(email: email, password: password);
      state = AuthState(status: AuthStatus.authenticated, userProfile: profile);
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: e.toString().replaceAll("Exception: ", ""),
      );
    }
  }

  // --- Sign Up Action ---
  Future<void> signUp(String email, String password, String fullName) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final profile = await _repository.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      state = AuthState(status: AuthStatus.authenticated, userProfile: profile);
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: e.toString().replaceAll("Exception: ", ""),
      );
    }
  }

  // --- Sign Out Action ---
  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _repository.signOut();
      state = AuthState(status: AuthStatus.unauthenticated);
    } catch (_) {
      state = AuthState(status: AuthStatus.unauthenticated);
    }
  }

  // --- Update Profile ---
  Future<void> updateProfile(UserProfile updatedProfile) async {
    state = state.copyWith(userProfile: updatedProfile); // update local state immediately
    
    try {
      final updated = await _repository.updateProfile(updatedProfile);
      state = state.copyWith(userProfile: updated);
    } catch (_) {
      // Offline fallback already updated state and queued in AuthRepository
    }
  }

  // --- Upload Avatar image to Supabase Storage ---
  Future<String?> uploadAvatar(List<int> fileBytes, String extension) async {
    if (state.userProfile == null) return null;
    final userId = state.userProfile!.id;
    final String path = '$userId.$extension';
    try {
      final storage = SupabaseService.client.storage;
      
      // Upload/overwrite to avatars bucket
      await storage.from('avatars').uploadBinary(
        path,
        Uint8List.fromList(fileBytes),
        fileOptions: const sb.FileOptions(upsert: true),
      );
      
      // Get public URL
      final String publicUrl = storage.from('avatars').getPublicUrl(path);
      
      // Update profile with new avatar URL
      final updatedProfile = state.userProfile!.copyWith(avatarUrl: publicUrl);
      await updateProfile(updatedProfile);
      
      return publicUrl;
    } catch (_) {
      return null;
    }
  }
}
