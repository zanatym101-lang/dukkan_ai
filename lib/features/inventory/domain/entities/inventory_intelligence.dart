final class InventoryProductSnapshot {
  const InventoryProductSnapshot({
    required this.productId,
    required this.name,
    required this.quantityOnHand,
    required this.reorderPoint,
    required this.salePriceMinor,
    required this.costPriceMinor,
    required this.trackStock,
  });

  final String productId;
  final String name;
  final double quantityOnHand;
  final double reorderPoint;
  final int salePriceMinor;
  final int costPriceMinor;
  final bool trackStock;

  bool get isLowStock => trackStock && quantityOnHand <= reorderPoint;
  double get discrepancyFromReorderPoint => quantityOnHand - reorderPoint;
}

final class StockMovementEntry {
  const StockMovementEntry({
    required this.id,
    required this.productName,
    required this.quantityDelta,
    required this.movementType,
    required this.createdAt,
    this.reason,
  });

  final String id;
  final String productName;
  final double quantityDelta;
  final String movementType;
  final DateTime createdAt;
  final String? reason;
}

final class InventoryCountSession {
  const InventoryCountSession({
    required this.id,
    required this.title,
    required this.status,
    required this.startedAt,
  });

  final String id;
  final String title;
  final String status;
  final DateTime startedAt;
}

final class InventoryIntelligenceSnapshot {
  const InventoryIntelligenceSnapshot({
    required this.products,
    required this.movements,
    required this.counts,
  });

  const InventoryIntelligenceSnapshot.empty()
    : products = const [],
      movements = const [],
      counts = const [];

  final List<InventoryProductSnapshot> products;
  final List<StockMovementEntry> movements;
  final List<InventoryCountSession> counts;

  List<InventoryProductSnapshot> get lowStockProducts {
    return products.where((product) => product.isLowStock).toList();
  }

  List<InventoryProductSnapshot> get discrepancies {
    return products
        .where((product) => product.trackStock && product.quantityOnHand < 0)
        .toList();
  }
}
