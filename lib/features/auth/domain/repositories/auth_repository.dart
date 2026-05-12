import '../../../../core/error/result.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<Result<AuthUser?>> currentUser();

  // TODO: Add sign-in, sign-out, passwordless, and tenant-aware auth contracts.
}
