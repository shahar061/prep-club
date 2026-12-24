/// Build-time configuration, passed with `--dart-define-from-file=env.json`
/// (see env.example.json) or `--dart-define=KEY=value`.
///
/// With no Supabase URL the app runs in demo mode: sign-in and the kitchen
/// live on the phone only, which is what tests and quick UI work use.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// The project's publishable ("anon") key. It is safe to ship in the app;
  /// row-level security is what protects the data.
  static const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Web OAuth client ID from Google Cloud. Without it the Google button is hidden.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  /// The import worker's address (worker/README.md). Without it, importing says
  /// it isn't switched on yet.
  static const importWorkerUrl = String.fromEnvironment('IMPORT_WORKER_URL');

  static bool get hasBackend => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
