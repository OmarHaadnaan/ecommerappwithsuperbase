import 'package:ecommerce/models/app_user.dart';
import 'package:ecommerce/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the authenticated user's profile (or null when signed out).
///
/// Rebuilds automatically whenever the Supabase auth state changes.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);

class AuthController extends AsyncNotifier<AppUser?> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AppUser?> build() async {
    final repo = ref.watch(authRepositoryProvider);

    // Update state in place when the auth state changes. We deliberately avoid
    // `invalidateSelf()` here: that re-runs build() and re-subscribes, which can
    // loop forever if the auth stream replays its current/initial session event
    // (showing an endless splash screen).
    var disposed = false;
    ref.onDispose(() => disposed = true);
    final sub = repo.authChanges.listen((_) async {
      final next = await AsyncValue.guard(() => repo.currentProfile());
      if (!disposed) state = next;
    });
    ref.onDispose(sub.cancel);

    return repo.currentProfile();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _repo.signIn(email: email, password: password);
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _repo.signUp(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _repo.signOut();
  }

  Future<void> refreshProfile() async {
    ref.invalidateSelf();
    await future;
  }

  void setProfile(AppUser user) => state = AsyncData(user);
}

/// Convenience accessor for the current profile value (may be null).
final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authControllerProvider).valueOrNull;
});

final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isAdmin ?? false;
});
