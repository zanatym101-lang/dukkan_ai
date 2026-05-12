import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/id_generator.dart';
import '../domain/entities/checkout_request.dart';
import 'pending_pos_operation.dart';

final pendingPosQueueProvider =
    NotifierProvider<PendingPosQueueNotifier, List<PendingPosOperation>>(
      PendingPosQueueNotifier.new,
    );

final class PendingPosQueueNotifier
    extends Notifier<List<PendingPosOperation>> {
  final _idGenerator = const IdGenerator();

  @override
  List<PendingPosOperation> build() => const [];

  void enqueue(CheckoutRequest request) {
    state = [
      ...state,
      PendingPosOperation(
        id: _idGenerator.newId(),
        request: request,
        createdAt: DateTimeUtils.nowUtc(),
      ),
    ];
  }

  void markFailed(String id, String error) {
    state = [
      for (final operation in state)
        if (operation.id == id)
          operation.copyWith(
            status: PendingPosOperationStatus.failed,
            retryCount: operation.retryCount + 1,
            lastError: error,
          )
        else
          operation,
    ];
  }

  void markCompleted(String id) {
    state = [
      for (final operation in state)
        if (operation.id == id)
          operation.copyWith(status: PendingPosOperationStatus.completed)
        else
          operation,
    ];
  }

  // TODO: Persist this queue locally and replay it with exponential backoff.
}
