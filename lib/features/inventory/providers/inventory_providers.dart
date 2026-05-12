import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/supabase/supabase_service.dart';
import '../../stores/providers/store_context_providers.dart';
import '../data/datasources/inventory_remote_data_source.dart';
import '../data/repositories/inventory_repository_impl.dart';
import '../domain/entities/inventory_intelligence.dart';
import '../domain/repositories/inventory_repository.dart';
import '../domain/services/stock_analytics_service.dart';
import '../domain/usecases/load_inventory_items.dart';

final stockAnalyticsServiceProvider = Provider<StockAnalyticsService>((ref) {
  return const StockAnalyticsService();
});

final inventoryRemoteDataSourceProvider = Provider<InventoryRemoteDataSource>(
  (ref) => InventoryRemoteDataSource(ref.watch(supabaseServiceProvider)),
);

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepositoryImpl(ref.watch(inventoryRemoteDataSourceProvider));
});

final loadInventoryItemsProvider = Provider<LoadInventoryItems>((ref) {
  return LoadInventoryItems(ref.watch(inventoryRepositoryProvider));
});

final inventorySnapshotProvider = FutureProvider<InventoryIntelligenceSnapshot>(
  (ref) async {
    final store = ref
        .watch(currentStoreProvider)
        .when(
          data: (store) => store,
          error: (error, stackTrace) => null,
          loading: () => null,
        );
    if (store == null) {
      return const InventoryIntelligenceSnapshot.empty();
    }

    final result = await ref.watch(loadInventoryItemsProvider).call(store.id);
    return result.when(
      success: (snapshot) => snapshot,
      failure: (failure) => throw failure,
    );
  },
);
