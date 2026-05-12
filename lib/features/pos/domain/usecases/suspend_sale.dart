import '../../../../core/error/result.dart';
import '../entities/pos_cart.dart';
import '../repositories/pos_repository.dart';

final class SuspendSale {
  const SuspendSale(this._repository);

  final PosRepository _repository;

  Future<Result<String>> call({
    required String storeId,
    required PosCart cart,
  }) {
    return _repository.suspendSale(storeId: storeId, cart: cart);
  }
}
