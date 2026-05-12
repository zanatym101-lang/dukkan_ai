import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_environment.dart';
import '../../core/logging/app_logger.dart';

final loggerProvider = Provider<AppLogger>((ref) {
  return AppLogger(environment: ref.watch(appEnvironmentProvider));
});
