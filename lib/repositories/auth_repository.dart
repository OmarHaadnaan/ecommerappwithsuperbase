import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:ecommerce/models/app_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.useMockBackend) return ref.watch(mockAuthRepositoryProvider);
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});

/// Backend-agnostic authentication contract.
abstract class AuthRepository {
  /// Emits whenever the authenticated user changes (sign in / out).
  Stream<void> get authChanges;

  /// Returns the current signed-in profile, or null when signed out.
  Future<AppUser?> currentProfile();

  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();

  Future<void> resetPassword(String email);

  Future<void> changePassword(String newPassword);
}

/// Handles authentication and the linked `users` profile row via Supabase.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Stream<void> get authChanges =>
      _client.auth.onAuthStateChange.map((_) {});

  @override
  Future<AppUser?> currentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    try {
      final data = await _client
          .from(Tables.users)
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (data == null) return null;
      return AppUser.fromJson(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim(), 'phone': phone.trim()},
      );
      final user = response.user;
      // The `handle_new_user` DB trigger creates the profile row. We also try
      // a client-side upsert when a session exists, but never fail sign-up if
      // it can't run (e.g. email confirmation is enabled so there's no session).
      if (user != null && _client.auth.currentSession != null) {
        try {
          await _client.from(Tables.users).upsert({
            'id': user.id,
            'full_name': fullName.trim(),
            'email': email.trim(),
            'phone': phone.trim(),
          });
        } catch (_) {
          // Ignored — the trigger handles profile creation.
        }
      }
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> changePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
