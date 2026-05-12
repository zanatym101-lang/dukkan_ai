import '../../../../core/error/result.dart';
import '../entities/pos_product.dart';
import '../repositories/pos_repository.dart';

final class SearchPosProducts {
  const SearchPosProducts(this._repository);

  final PosRepository _repository;

  Future<Result<List<PosProduct>>> call({
    required String storeId,
    required String query,
  }) {
    return _repository.searchProducts(storeId: storeId, query: query);
  }
}
