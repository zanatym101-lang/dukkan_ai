import '../repositories/purchases_repository.dart';

final class LoadPurchaseOrders {
  const LoadPurchaseOrders(this._repository);

  final PurchasesRepository _repository;

  PurchasesRepository get repository => _repository;

  // TODO: Add purchase workflow querying after procurement schema is finalized.
}
