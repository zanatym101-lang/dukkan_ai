import '../../../../core/error/result.dart';
import '../entities/checkout_request.dart';
import '../entities/sale_result.dart';
import '../repositories/pos_repository.dart';

final class ProcessSaleCheckout {
  const ProcessSaleCheckout(this._repository);

  final PosRepository _repository;

  Future<Result<SaleResult>> call(CheckoutRequest request) {
    return _repository.processSale(request);
  }
}
