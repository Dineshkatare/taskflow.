/// Supabase connection settings, read at build time.
///
/// Values are never committed. Pass them when running or building:
///
/// ```bash
/// flutter run --dart-define-from-file=env.json
/// ```
///
/// where `env.json` (git-ignored, see `env.example.json`) holds
/// `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.
class SupabaseConfig {
  const SupabaseConfig._();

  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Deep link Supabase sends the user back to after Google sign in on
  /// Android and iOS. Must also be listed under Auth > URL Configuration >
  /// Redirect URLs in the Supabase dashboard.
  static const mobileRedirectUrl = 'com.dineshkatare.taskflow://login-callback';

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
