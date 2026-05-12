final class DashboardSnapshot {
  const DashboardSnapshot({
    required this.todaySalesMinor,
    required this.todayProfitMinor,
    required this.treasuryInflowMinor,
    required this.expenseMinor,
    required this.lowStockCount,
    required this.cashierOpenCount,
    required this.cashierDiscrepancyCount,
    required this.recentSales,
    required this.lowStockProducts,
    required this.aiInsights,
    required this.dailySummary,
  });

  const DashboardSnapshot.empty()
    : todaySalesMinor = 0,
      todayProfitMinor = 0,
      treasuryInflowMinor = 0,
      expenseMinor = 0,
      lowStockCount = 0,
      cashierOpenCount = 0,
      cashierDiscrepancyCount = 0,
      recentSales = const [],
      lowStockProducts = const [],
      aiInsights = const [],
      dailySummary = null;

  final int todaySalesMinor;
  final int todayProfitMinor;
  final int treasuryInflowMinor;
  final int expenseMinor;
  final int lowStockCount;
  final int cashierOpenCount;
  final int cashierDiscrepancyCount;
  final List<RecentSaleSummary> recentSales;
  final List<LowStockProductSummary> lowStockProducts;
  final List<AiInsightSummary> aiInsights;
  final DailyBusinessSummary? dailySummary;
}

final class RecentSaleSummary {
  const RecentSaleSummary({
    required this.id,
    required this.totalMinor,
    required this.paidMinor,
    required this.dueMinor,
    required this.completedAt,
  });

  final String id;
  final int totalMinor;
  final int paidMinor;
  final int dueMinor;
  final DateTime completedAt;
}

final class LowStockProductSummary {
  const LowStockProductSummary({
    required this.productId,
    required this.name,
    required this.quantityOnHand,
    required this.reorderPoint,
  });

  final String productId;
  final String name;
  final double quantityOnHand;
  final double reorderPoint;
}

final class AiInsightSummary {
  const AiInsightSummary({
    required this.id,
    required this.category,
    required this.severity,
    required this.title,
    required this.message,
    required this.generatedAt,
  });

  final String id;
  final String category;
  final String severity;
  final String title;
  final String message;
  final DateTime generatedAt;
}

final class DailyBusinessSummary {
  const DailyBusinessSummary({
    required this.businessDate,
    required this.totalSalesMinor,
    required this.totalProfitMinor,
    required this.treasuryInflowMinor,
    required this.expenseMinor,
    required this.lowStockCount,
    required this.discrepancyCount,
  });

  final DateTime businessDate;
  final int totalSalesMinor;
  final int totalProfitMinor;
  final int treasuryInflowMinor;
  final int expenseMinor;
  final int lowStockCount;
  final int discrepancyCount;
}
