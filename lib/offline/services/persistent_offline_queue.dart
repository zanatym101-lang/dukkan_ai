import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/date_time_utils.dart';
import '../../core/utils/id_generator.dart';
import '../domain/offline_operation.dart';

final persistentOfflineQueueProvider =
    AsyncNotifierProvider<PersistentOfflineQueue, List<OfflineOperation>>(
      PersistentOfflineQueue.new,
    );

final class PersistentOfflineQueue
    extends AsyncNotifier<List<OfflineOperation>> {
  static const _storageKey = 'dukkan_ai.offline_operations';
  final _ids = const IdGenerator();

  @override
  Future<List<OfflineOperation>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? const [];
    return raw
        .map(
          (item) => OfflineOperation.fromJson(
            jsonDecode(item) as Map<String, dynamic>,
          ),
        )
        .toList(growable: false);
  }

  Future<void> enqueue({
    required String type,
    required Map<String, dynamic> payload,
    String? storeId,
  }) async {
    final current =
        state.when(
          data: (operations) => operations,
          error: (_, _) => null,
          loading: () => null,
        ) ??
        await future;
    final next = [
      ...current,
      OfflineOperation(
        id: _ids.newId(),
        type: type,
        storeId: storeId,
        payload: payload,
        createdAt: DateTimeUtils.nowUtc(),
      ),
    ];
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> markFailed(String id, String error) async {
    final current =
        state.when(
          data: (operations) => operations,
          error: (_, _) => null,
          loading: () => null,
        ) ??
        await future;
    final next = [
      for (final operation in current)
        if (operation.id == id)
          operation.copyWith(
            status: OfflineOperationStatus.failed,
            retryCount: operation.retryCount + 1,
            lastError: error,
          )
        else
          operation,
    ];
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> _persist(List<OfflineOperation> operations) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      operations.map((operation) => operation.encode()).toList(),
    );
  }
}
