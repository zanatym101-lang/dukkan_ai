final class StoreEntity {
  const StoreEntity({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.currencyCode,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String countryCode;
  final String currencyCode;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
}
