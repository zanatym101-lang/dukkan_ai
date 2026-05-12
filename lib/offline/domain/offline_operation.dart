import 'dart:convert';

final class OfflineOperation {
  const OfflineOperation({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.storeId,
    this.status = OfflineOperationStatus.pending,
    this.retryCount = 0,
    this.lastError,
  });

  factory OfflineOperation.fromJson(Map<String, dynamic> json) {
    return OfflineOperation(
      id: json['id'] as String,
      type: json['type'] as String,
      storeId: json['storeId'] as String?,
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: OfflineOperationStatus.values.byName(
        json['status'] as String? ?? OfflineOperationStatus.pending.name,
      ),
      retryCount: json['retryCount'] as int? ?? 0,
      lastError: json['lastError'] as String?,
    );
  }

  final String id;
  final String type;
  final String? storeId;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final OfflineOperationStatus status;
  final int retryCount;
  final String? lastError;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'storeId': storeId,
      'payload': payload,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
      'retryCount': retryCount,
      'lastError': lastError,
    };
  }

  String encode() => jsonEncode(toJson());

  OfflineOperation copyWith({
    OfflineOperationStatus? status,
    int? retryCount,
    String? lastError,
  }) {
    return OfflineOperation(
      id: id,
      type: type,
      storeId: storeId,
      payload: payload,
      createdAt: createdAt,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
    );
  }
}

enum OfflineOperationStatus { pending, syncing, failed, completed, conflict }
