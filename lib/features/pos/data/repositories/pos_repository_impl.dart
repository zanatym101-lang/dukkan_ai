import '../../../../core/error/result.dart';
import '../../../../services/supabase/supabase_exception_mapper.dart';
import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/pos_cart.dart';
import '../../domain/entities/pos_product.dart';
import '../../domain/entities/sale_result.dart';
import '../../domain/repositories/pos_repository.dart';
import '../datasources/pos_remote_data_source.dart';

final class PosRepositoryImpl implements PosRepository {
  const PosRepositoryImpl(this._remoteDataSource);

  final PosRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<PosProduct>>> searchProducts({
    required String storeId,
    required String query,
  }) async {
    try {
      final products = await _remoteDataSource.searchProducts(
        storeId: storeId,
        query: query,
      );
      return Success(products.map((product) => product.toDomain()).toList());
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تحميل منتجات نقطة البيع.',
        ),
      );
    }
  }

  @override
  Future<Result<SaleResult>> processSale(CheckoutRequest request) async {
    try {
      final saleId = await _remoteDataSource.processSale(request);
      return Success(SaleResult(saleId: saleId));
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر إتمام عملية البيع.',
        ),
      );
    }
  }

  @override
  Future<Result<String>> suspendSale({
    required String storeId,
    required PosCart cart,
  }) async {
    try {
      final id = await _remoteDataSource.suspendSale(
        storeId: storeId,
        cartSnapshot: cart.toJson(),
        customerId: cart.customerId,
        note: cart.note,
      );
      return Success(id);
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تعليق عملية البيع.',
        ),
      );
    }
  }
}
