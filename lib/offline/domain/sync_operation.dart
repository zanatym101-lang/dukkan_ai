import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_operation.freezed.dart';

enum SyncOperationType { create, update, delete }

@freezed
abstract class SyncOperation with _$SyncOperation {
  const factory SyncOperation({
    required String id,
    required String aggregateType,
    required String aggregateId,
    required SyncOperationType type,
    required DateTime createdAt,
    @Default(0) int retryCount,
    @Default(<String, Object?>{}) Map<String, Object?> payload,
  }) = _SyncOperation;
}
