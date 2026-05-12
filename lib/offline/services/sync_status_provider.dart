import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_service.dart';
import 'persistent_offline_queue.dart';

final syncStatusProvider = StreamProvider<SyncStatus>((ref) async* {
  final connectivity = ref.watch(connectivityServiceProvider);
  final queue = ref.watch(persistentOfflineQueueProvider);

  yield SyncStatus(
    isOnline: await connectivity.isOnline,
    pendingOperations: _pendingOperations(queue),
  );

  await for (final _ in connectivity.changes) {
    yield SyncStatus(
      isOnline: await connectivity.isOnline,
      pendingOperations: _pendingOperations(
        ref.read(persistentOfflineQueueProvider),
      ),
    );
  }
});

int _pendingOperations(AsyncValue<Object?> queue) {
  return queue.when(
    data: (operations) => operations is List ? operations.length : 0,
    error: (_, _) => 0,
    loading: () => 0,
  );
}

final class SyncStatus {
  const SyncStatus({required this.isOnline, required this.pendingOperations});

  final bool isOnline;
  final int pendingOperations;
}
