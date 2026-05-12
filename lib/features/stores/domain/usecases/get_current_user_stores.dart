import '../../../../core/error/result.dart';
import '../entities/store_entity.dart';
import '../repositories/store_context_repository.dart';

final class GetCurrentUserStores {
  const GetCurrentUserStores(this._repository);

  final StoreContextRepository _repository;

  Future<Result<List<StoreEntity>>> call() {
    return _repository.fetchCurrentUserStores();
  }
}
