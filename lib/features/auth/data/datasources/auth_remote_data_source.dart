import '../../../../services/supabase/supabase_auth_service.dart';
import '../dtos/user_dto.dart';

final class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._authService);

  final SupabaseAuthService _authService;

  UserDto? currentUser() {
    final user = _authService.currentUser;
    if (user == null) {
      return null;
    }

    return UserDto.fromSupabaseUser(user);
  }
}
