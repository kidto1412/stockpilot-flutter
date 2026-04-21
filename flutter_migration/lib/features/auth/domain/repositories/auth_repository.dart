import '../../../../core/usecase/result.dart';
import '../entities/auth_user_entity.dart';

abstract class AuthRepository {
  Future<Result<void>> login({
    required String username,
    required String password,
  });

  Future<Result<AuthUserEntity>> getProfile({String? role});

  Future<Result<void>> logout();
}
