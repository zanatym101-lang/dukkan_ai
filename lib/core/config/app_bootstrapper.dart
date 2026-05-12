import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logging/app_logger.dart';
import 'app_environment.dart';

final class AppBootstrapper {
  const AppBootstrapper._();

  static Future<void> initialize({
    required AppEnvironment environment,
    required AppLogger logger,
  }) async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      logger.error('Flutter framework error', details.exception, details.stack);
    };

    if (environment.supabase.isConfigured) {
      await Supabase.initialize(
        url: environment.supabase.url,
        anonKey: environment.supabase.anonKey,
      );
      logger.info('Supabase initialized for ${environment.name}');
      return;
    }

    logger.warning(
      'Supabase is not configured. Provide SUPABASE_URL and SUPABASE_ANON_KEY.',
    );
  }
}
