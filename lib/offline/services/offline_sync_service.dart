import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/error/result.dart';
import '../domain/sync_operation.dart';

final offlineSyncServiceProvider = Provider<OfflineSyncService>((ref) {
  return OfflineSyncService();
});

final class OfflineSyncService {
  final _queue = <SyncOperation>[];

  List<SyncOperation> get pendingOperations => List.unmodifiable(_queue);

  Future<Result<void>> enqueue(SyncOperation operation) async {
    _queue.add(operation);
    return const Success(null);
  }

  Future<Result<List<SyncOperation>>> nextBatch() async {
    return Success(_queue.take(AppConstants.syncBatchSize).toList());
  }

  // TODO: Persist the queue in a local database and replay it through
  // aggregate-specific sync handlers with conflict resolution policies.
}
