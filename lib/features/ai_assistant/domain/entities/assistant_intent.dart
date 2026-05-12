enum AssistantIntent {
  salesSummary,
  profitSummary,
  lowStock,
  customerDebts,
  treasuryBalances,
  topProducts,
  suspiciousActivity,
  unknown;

  String get labelAr {
    return switch (this) {
      AssistantIntent.salesSummary => 'ملخص المبيعات',
      AssistantIntent.profitSummary => 'ملخص الربح',
      AssistantIntent.lowStock => 'المخزون المنخفض',
      AssistantIntent.customerDebts => 'ديون العملاء',
      AssistantIntent.treasuryBalances => 'الخزينة',
      AssistantIntent.topProducts => 'أعلى المنتجات',
      AssistantIntent.suspiciousActivity => 'نشاط مشبوه',
      AssistantIntent.unknown => 'غير معروف',
    };
  }
}
