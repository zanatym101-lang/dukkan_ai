import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/supabase/supabase_service.dart';
import '../../stores/providers/store_context_providers.dart';
import '../data/datasources/treasury_remote_data_source.dart';
import '../data/repositories/treasury_repository_impl.dart';
import '../domain/entities/cashier_session.dart';
import '../domain/repositories/treasury_repository.dart';
import '../domain/usecases/load_treasury_snapshot.dart';

final treasuryRemoteDataSourceProvider = Provider<TreasuryRemoteDataSource>(
  (ref) => TreasuryRemoteDataSource(ref.watch(supabaseServiceProvider)),
);

final treasuryRepositoryProvider = Provider<TreasuryRepository>((ref) {
  return TreasuryRepositoryImpl(ref.watch(treasuryRemoteDataSourceProvider));
});

final loadTreasurySnapshotProvider = Provider<LoadTreasurySnapshot>((ref) {
  return LoadTreasurySnapshot(ref.watch(treasuryRepositoryProvider));
});

final treasuryClosingSnapshotProvider = FutureProvider<TreasuryClosingSnapshot>(
  (ref) async {
    final store = ref
        .watch(currentStoreProvider)
        .when(
          data: (store) => store,
          error: (error, stackTrace) => null,
          loading: () => null,
        );
    if (store == null) {
      return const TreasuryClosingSnapshot.empty();
    }

    final result = await ref.watch(loadTreasurySnapshotProvider).call(store.id);
    return result.when(
      success: (snapshot) => snapshot,
      failure: (failure) => throw failure,
    );
  },
);
