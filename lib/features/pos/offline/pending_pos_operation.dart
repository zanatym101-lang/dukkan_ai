import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/checkout_request.dart';

part 'pending_pos_operation.freezed.dart';
part 'pending_pos_operation.g.dart';

enum PendingPosOperationStatus { pending, syncing, failed, completed }

@freezed
abstract class PendingPosOperation with _$PendingPosOperation {
  const factory PendingPosOperation({
    required String id,
    required CheckoutRequest request,
    required DateTime createdAt,
    @Default(PendingPosOperationStatus.pending)
    PendingPosOperationStatus status,
    @Default(0) int retryCount,
    String? lastError,
  }) = _PendingPosOperation;

  factory PendingPosOperation.fromJson(Map<String, dynamic> json) =>
      _$PendingPosOperationFromJson(json);
}
