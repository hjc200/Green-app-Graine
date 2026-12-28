/// Configuration commune, lue au lancement via --dart-define.
///
/// Lancer avec le faux backend (par défaut, aucune configuration) :
///   flutter run
///
/// Lancer avec Supabase (fichier env.json, ignoré par Git) :
///   flutter run --dart-define-from-file=env.json
///
/// IMPORTANT : on n'utilise ici que la clé "anon" de Supabase.
/// La clé "service_role" ne doit JAMAIS apparaître dans l'application ni sur GitHub.
class AppConfig {
  AppConfig._();

  static const bool useFakeBackend =
      bool.fromEnvironment('USE_FAKE_BACKEND', defaultValue: true);

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
