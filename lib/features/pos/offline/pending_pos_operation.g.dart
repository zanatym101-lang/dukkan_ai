// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_pos_operation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PendingPosOperation _$PendingPosOperationFromJson(
  Map<String, dynamic> json,
) => _PendingPosOperation(
  id: json['id'] as String,
  request: CheckoutRequest.fromJson(json['request'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  status:
      $enumDecodeNullable(_$PendingPosOperationStatusEnumMap, json['status']) ??
      PendingPosOperationStatus.pending,
  retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
  lastError: json['lastError'] as String?,
);

Map<String, dynamic> _$PendingPosOperationToJson(
  _PendingPosOperation instance,
) => <String, dynamic>{
  'id': instance.id,
  'request': instance.request,
  'createdAt': instance.createdAt.toIso8601String(),
  'status': _$PendingPosOperationStatusEnumMap[instance.status]!,
  'retryCount': instance.retryCount,
  'lastError': instance.lastError,
};

const _$PendingPosOperationStatusEnumMap = {
  PendingPosOperationStatus.pending: 'pending',
  PendingPosOperationStatus.syncing: 'syncing',
  PendingPosOperationStatus.failed: 'failed',
  PendingPosOperationStatus.completed: 'completed',
};
