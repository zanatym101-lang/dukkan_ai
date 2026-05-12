import '../../domain/entities/store_entity.dart';

final class StoreDto {
  const StoreDto({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.currencyCode,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StoreDto.fromJson(Map<String, Object?> json) {
    return StoreDto(
      id: json['id'] as String,
      name: json['name'] as String,
      countryCode: json['country_code'] as String,
      currencyCode: json['currency_code'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toUtc(),
    );
  }

  final String id;
  final String name;
  final String countryCode;
  final String currencyCode;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  StoreEntity toDomain() {
    return StoreEntity(
      id: id,
      name: name,
      countryCode: countryCode,
      currencyCode: currencyCode,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
