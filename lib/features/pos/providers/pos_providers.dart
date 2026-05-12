import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/supabase/supabase_service.dart';
import '../../stores/providers/store_context_providers.dart';
import '../data/datasources/pos_remote_data_source.dart';
import '../data/repositories/pos_repository_impl.dart';
import '../domain/entities/pos_product.dart';
import '../domain/repositories/pos_repository.dart';
import '../domain/services/money_formatter.dart';
import '../domain/usecases/process_sale_checkout.dart';
import '../domain/usecases/search_pos_products.dart';
import '../domain/usecases/start_pos_session.dart';
import '../domain/usecases/suspend_sale.dart';

final moneyFormatterProvider = Provider<MoneyFormatter>((ref) {
  return MoneyFormatter();
});

final posRemoteDataSourceProvider = Provider<PosRemoteDataSource>((ref) {
  return PosRemoteDataSource(ref.watch(supabaseServiceProvider));
});

final posRepositoryProvider = Provider<PosRepository>((ref) {
  return PosRepositoryImpl(ref.watch(posRemoteDataSourceProvider));
});

final startPosSessionProvider = Provider<StartPosSession>((ref) {
  return StartPosSession(ref.watch(posRepositoryProvider));
});

final searchPosProductsProvider = Provider<SearchPosProducts>((ref) {
  return SearchPosProducts(ref.watch(posRepositoryProvider));
});

final processSaleCheckoutProvider = Provider<ProcessSaleCheckout>((ref) {
  return ProcessSaleCheckout(ref.watch(posRepositoryProvider));
});

final suspendSaleProvider = Provider<SuspendSale>((ref) {
  return SuspendSale(ref.watch(posRepositoryProvider));
});

final posSearchQueryProvider = NotifierProvider<PosSearchQueryNotifier, String>(
  PosSearchQueryNotifier.new,
);

final class PosSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) {
    state = value;
  }

  void clear() {
    state = '';
  }
}

final posProductsProvider = FutureProvider<List<PosProduct>>((ref) async {
  final store = ref
      .watch(currentStoreProvider)
      .when(
        data: (store) => store,
        error: (error, stackTrace) => null,
        loading: () => null,
      );
  if (store == null) {
    return const [];
  }

  final query = ref.watch(posSearchQueryProvider);
  final result = await ref
      .watch(searchPosProductsProvider)
      .call(storeId: store.id, query: query);

  return result.when(
    success: (products) => products,
    failure: (failure) => throw failure,
  );
});
