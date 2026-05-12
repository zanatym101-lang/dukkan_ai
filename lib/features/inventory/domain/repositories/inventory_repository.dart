import '../../../../core/error/result.dart';
import '../entities/inventory_intelligence.dart';

abstract interface class InventoryRepository {
  Future<Result<InventoryIntelligenceSnapshot>> loadSnapshot(String storeId);

  Future<Result<String>> applyAdjustment({
    required String storeId,
    required String productId,
    required double quantityDelta,
    required String reason,
  });

  Future<Result<String>> createCountSession({
    required String storeId,
    required String title,
  });
}
