import '../../../../core/error/result.dart';
import '../entities/store_entity.dart';

abstract interface class StoreContextRepository {
  Future<Result<List<StoreEntity>>> fetchCurrentUserStores();

  // TODO: Add create-store onboarding and membership invitation contracts.
}
