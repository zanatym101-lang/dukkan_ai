import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_environment.dart';
import '../../core/error/app_exception.dart';
import 'supabase_config.dart';

final supabaseConfigProvider = Provider<SupabaseConfig>((ref) {
  return SupabaseConfig.fromEnvironment(ref.watch(appEnvironmentProvider));
});

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  final config = ref.watch(supabaseConfigProvider);
  if (!config.isConfigured) {
    return null;
  }

  return Supabase.instance.client;
});

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService(ref.watch(supabaseClientProvider));
});

final class SupabaseService {
  const SupabaseService(this.client);

  final SupabaseClient? client;

  bool get isConfigured => client != null;

  SupabaseClient requireClient() {
    final configuredClient = client;
    if (configuredClient == null) {
      throw const AppException(
        'Supabase is not configured. Provide SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }

    return configuredClient;
  }
}
