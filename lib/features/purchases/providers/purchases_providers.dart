import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/purchases_repository_impl.dart';
import '../domain/repositories/purchases_repository.dart';
import '../domain/usecases/load_purchase_orders.dart';

final purchasesRepositoryProvider = Provider<PurchasesRepository>((ref) {
  return const PurchasesRepositoryImpl();
});

final loadPurchaseOrdersProvider = Provider<LoadPurchaseOrders>((ref) {
  return LoadPurchaseOrders(ref.watch(purchasesRepositoryProvider));
});
