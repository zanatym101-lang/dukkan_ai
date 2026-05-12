import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_bootstrapper.dart';
import 'core/config/app_environment.dart';
import 'core/logging/app_logger.dart';
import 'core/providers/app_provider_observer.dart';

Future<void> main() async {
  final environment = AppEnvironment.fromDartDefines();
  final logger = AppLogger(environment: environment);

  await runZonedGuarded(
    () async {
      await AppBootstrapper.initialize(
        environment: environment,
        logger: logger,
      );

      runApp(
        ProviderScope(
          observers: [AppProviderObserver(logger)],
          overrides: [appEnvironmentProvider.overrideWithValue(environment)],
          child: const DukkanAiApp(),
        ),
      );
    },
    (error, stackTrace) {
      logger.fatal('Unhandled application error', error, stackTrace);
    },
  );
}
