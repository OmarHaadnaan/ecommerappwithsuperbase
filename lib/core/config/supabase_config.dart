/// Supabase configuration.
///
/// These values come from your Supabase project:
///   Dashboard -> Project Settings (gear) -> API.
///
/// You can also override them at build time with --dart-define, e.g.
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=...
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://fuvjuzzpxhhiamicrpsb.supabase.co',
  );

  /// The "publishable" (or legacy "anon public") key — safe to ship in a
  /// client app. Supabase's newer projects use the `sb_publishable_...` format.
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_vZNM4WRzaZGDwnpiAfWbVg_ECF4aHPP',
  );

  /// Storage buckets used by the app.
  static const String productImagesBucket = 'product-images';
  static const String categoryImagesBucket = 'category-images';
  static const String avatarsBucket = 'avatars';

  static bool get isConfigured =>
      !url.contains('YOUR_PROJECT_REF') && !publishableKey.contains('YOUR_');
}
