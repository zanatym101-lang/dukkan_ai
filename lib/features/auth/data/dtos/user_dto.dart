import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import '../../domain/entities/auth_user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

@freezed
abstract class UserDto with _$UserDto {
  const UserDto._();

  const factory UserDto({
    required String id,
    required DateTime createdAt,
    String? email,
    String? phone,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  factory UserDto.fromSupabaseUser(User user) {
    return UserDto(
      id: user.id,
      email: user.email,
      phone: user.phone,
      createdAt:
          DateTime.tryParse(user.createdAt)?.toUtc() ?? DateTime.now().toUtc(),
    );
  }

  AuthUser toDomain() {
    return AuthUser(id: id, email: email, phone: phone, createdAt: createdAt);
  }
}
