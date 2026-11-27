class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.anonKey});

  final String url;
  final String anonKey;

  factory SupabaseConfig.fromEnvironment() {
    return SupabaseConfig(
      url: const String.fromEnvironment('SUPABASE_URL'),
      anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  void validate() {
    if (url.trim().isEmpty) {
      throw ArgumentError('SUPABASE_URL belum diatur.');
    }

    if (anonKey.trim().isEmpty) {
      throw ArgumentError('SUPABASE_ANON_KEY belum diatur.');
    }
  }
}
