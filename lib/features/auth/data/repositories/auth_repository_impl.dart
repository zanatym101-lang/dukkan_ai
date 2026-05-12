import '../../../../core/error/app_failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<Result<AuthUser?>> currentUser() async {
    try {
      return Success(_remoteDataSource.currentUser()?.toDomain());
    } on Object catch (error) {
      return Failure(
        AppFailure(
          message: 'تعذر تحميل بيانات المستخدم.',
          kind: FailureKind.unexpected,
          cause: error,
        ),
      );
    }
  }
}
