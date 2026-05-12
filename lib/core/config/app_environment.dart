import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppEnvironmentName { development, staging, production }

final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.fromDartDefines(),
);

final class AppEnvironment {
  const AppEnvironment({
    required this.name,
    required this.supabase,
    required this.enableVerboseLogs,
  });

  factory AppEnvironment.fromDartDefines() {
    const rawName = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );

    return AppEnvironment(
      name: switch (rawName) {
        'production' => AppEnvironmentName.production,
        'staging' => AppEnvironmentName.staging,
        _ => AppEnvironmentName.development,
      },
      supabase: const SupabaseEnvironment(
        url: String.fromEnvironment('SUPABASE_URL'),
        anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
      ),
      enableVerboseLogs: const bool.fromEnvironment(
        'ENABLE_VERBOSE_LOGS',
        defaultValue: true,
      ),
    );
  }

  final AppEnvironmentName name;
  final SupabaseEnvironment supabase;
  final bool enableVerboseLogs;

  bool get isProduction => name == AppEnvironmentName.production;
}

final class SupabaseEnvironment {
  const SupabaseEnvironment({required this.url, required this.anonKey});

  final String url;
  final String anonKey;

  bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
