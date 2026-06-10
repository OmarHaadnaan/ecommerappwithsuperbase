/// Global runtime configuration.
class AppConfig {
  const AppConfig._();

  /// When true the app runs entirely on an in-memory demo backend with sample
  /// data — no Supabase project required. This lets the app run out of the box.
  ///
  /// To use a real Supabase backend instead:
  ///   1. Fill in `SupabaseConfig` (or pass --dart-define values), and
  ///   2. Run with: flutter run --dart-define=USE_MOCK=false
  static const bool useMockBackend =
      bool.fromEnvironment('USE_MOCK', defaultValue: false);
}
