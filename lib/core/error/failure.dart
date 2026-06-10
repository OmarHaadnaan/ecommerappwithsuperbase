import 'package:supabase_flutter/supabase_flutter.dart';

/// A normalized application error with a user-friendly [message].
class AppFailure implements Exception {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;

  /// Converts low-level exceptions into a friendly [AppFailure].
  factory AppFailure.from(Object error) {
    if (error is AppFailure) return error;
    if (error is AuthException) {
      return AppFailure(error.message, cause: error);
    }
    if (error is PostgrestException) {
      return AppFailure(error.message, cause: error);
    }
    if (error is StorageException) {
      return AppFailure(error.message, cause: error);
    }
    return AppFailure(
      'Something went wrong. Please try again.',
      cause: error,
    );
  }

  @override
  String toString() => message;
}
