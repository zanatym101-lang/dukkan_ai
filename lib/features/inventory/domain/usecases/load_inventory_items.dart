import '../../../../core/error/result.dart';
import '../entities/inventory_intelligence.dart';
import '../repositories/inventory_repository.dart';

final class LoadInventoryItems {
  const LoadInventoryItems(this._repository);

  final InventoryRepository _repository;

  Future<Result<InventoryIntelligenceSnapshot>> call(String storeId) {
    return _repository.loadSnapshot(storeId);
  }
}
