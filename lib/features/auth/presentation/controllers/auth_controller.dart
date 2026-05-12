import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth_user.dart';
import '../../providers/auth_providers.dart';

final authControllerProvider = FutureProvider<AuthUser?>((ref) async {
  final result = await ref.watch(getCurrentUserProvider).call();
  return result.when(
    success: (user) => user,
    failure: (failure) => throw failure,
  );
});
