import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/supabase/supabase_service.dart';
import '../data/datasources/store_remote_data_source.dart';
import '../data/repositories/store_context_repository_impl.dart';
import '../domain/entities/store_entity.dart';
import '../domain/repositories/store_context_repository.dart';
import '../domain/usecases/get_current_user_stores.dart';

final storeRemoteDataSourceProvider = Provider<StoreRemoteDataSource>((ref) {
  return StoreRemoteDataSource(ref.watch(supabaseServiceProvider));
});

final storeContextRepositoryProvider = Provider<StoreContextRepository>((ref) {
  return StoreContextRepositoryImpl(ref.watch(storeRemoteDataSourceProvider));
});

final getCurrentUserStoresProvider = Provider<GetCurrentUserStores>((ref) {
  return GetCurrentUserStores(ref.watch(storeContextRepositoryProvider));
});

final availableStoresProvider = FutureProvider<List<StoreEntity>>((ref) async {
  final result = await ref.watch(getCurrentUserStoresProvider).call();
  return result.when(
    success: (stores) => stores,
    failure: (failure) => throw failure,
  );
});

final selectedStoreIdProvider =
    NotifierProvider<SelectedStoreIdNotifier, String?>(
      SelectedStoreIdNotifier.new,
    );

final class SelectedStoreIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? storeId) {
    state = storeId;
  }

  void clear() {
    state = null;
  }
}

final currentStoreProvider = Provider<AsyncValue<StoreEntity?>>((ref) {
  final stores = ref.watch(availableStoresProvider);
  final selectedStoreId = ref.watch(selectedStoreIdProvider);

  return stores.whenData((availableStores) {
    if (availableStores.isEmpty) {
      return null;
    }

    if (selectedStoreId == null) {
      return availableStores.first;
    }

    return availableStores
            .where((store) => store.id == selectedStoreId)
            .firstOrNull ??
        availableStores.first;
  });
});

final currentStoreSelectorProvider = Provider<CurrentStoreSelector>((ref) {
  return CurrentStoreSelector(
    onSelect: (storeId) {
      ref.read(selectedStoreIdProvider.notifier).select(storeId);
    },
  );
});

final class CurrentStoreSelector {
  const CurrentStoreSelector({required this.onSelect});

  final void Function(String? storeId) onSelect;

  void select(StoreEntity? store) {
    onSelect(store?.id);
  }

  void clear() {
    onSelect(null);
  }
}
