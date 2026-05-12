import '../../../../core/error/result.dart';
import '../entities/checkout_request.dart';
import '../entities/pos_cart.dart';
import '../entities/pos_product.dart';
import '../entities/sale_result.dart';

abstract interface class PosRepository {
  Future<Result<List<PosProduct>>> searchProducts({
    required String storeId,
    required String query,
  });

  Future<Result<SaleResult>> processSale(CheckoutRequest request);

  Future<Result<String>> suspendSale({
    required String storeId,
    required PosCart cart,
  });

  // TODO: Add suspended sale persistence, receipt lookup, and void sale contracts.
}
