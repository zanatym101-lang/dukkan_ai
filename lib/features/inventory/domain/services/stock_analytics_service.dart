import '../entities/inventory_intelligence.dart';

final class StockAnalyticsService {
  const StockAnalyticsService();

  List<InventoryProductSnapshot> detectLowStock(
    InventoryIntelligenceSnapshot snapshot,
  ) {
    return snapshot.lowStockProducts;
  }

  List<InventoryProductSnapshot> detectDiscrepancies(
    InventoryIntelligenceSnapshot snapshot,
  ) {
    return snapshot.discrepancies;
  }
}
