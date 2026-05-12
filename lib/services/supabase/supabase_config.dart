import '../../core/config/app_environment.dart';

final class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.anonKey});

  factory SupabaseConfig.fromEnvironment(AppEnvironment environment) {
    return SupabaseConfig(
      url: environment.supabase.url,
      anonKey: environment.supabase.anonKey,
    );
  }

  final String url;
  final String anonKey;

  bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
