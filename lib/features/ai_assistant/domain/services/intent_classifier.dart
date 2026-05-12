import '../entities/assistant_intent.dart';

final class IntentClassifier {
  const IntentClassifier();

  AssistantIntent classify(String query) {
    final text = query.toLowerCase();
    if (text.contains('مبيعات') || text.contains('sales')) {
      return AssistantIntent.salesSummary;
    }
    if (text.contains('ربح') || text.contains('profit')) {
      return AssistantIntent.profitSummary;
    }
    if (text.contains('مخزون') || text.contains('stock')) {
      return AssistantIntent.lowStock;
    }
    if (text.contains('دين') || text.contains('debt')) {
      return AssistantIntent.customerDebts;
    }
    if (text.contains('خزينة') || text.contains('cash')) {
      return AssistantIntent.treasuryBalances;
    }
    if (text.contains('أفضل') || text.contains('top')) {
      return AssistantIntent.topProducts;
    }
    if (text.contains('مشبوه') || text.contains('فرق')) {
      return AssistantIntent.suspiciousActivity;
    }
    return AssistantIntent.unknown;
  }
}
