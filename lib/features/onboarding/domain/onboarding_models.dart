final class OnboardingProductDraft {
  const OnboardingProductDraft({
    required this.name,
    required this.salePriceMinor,
    required this.costPriceMinor,
    required this.quantityOnHand,
    this.barcode,
  });

  final String name;
  final int salePriceMinor;
  final int costPriceMinor;
  final double quantityOnHand;
  final String? barcode;

  Map<String, Object?> toJson() {
    return {
      'name_ar': name,
      'sale_price': salePriceMinor / 100,
      'cost_price': costPriceMinor / 100,
      'quantity_on_hand': quantityOnHand,
      if (barcode != null && barcode!.isNotEmpty) 'barcode': barcode,
    };
  }
}

final class StoreOnboardingRequest {
  const StoreOnboardingRequest({
    required this.storeName,
    required this.businessType,
    required this.openingCashMinor,
    required this.products,
  });

  final String storeName;
  final String businessType;
  final int openingCashMinor;
  final List<OnboardingProductDraft> products;
}
