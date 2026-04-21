import '../../../../core/usecase/result.dart';
import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class GetProfileUseCase {
  const GetProfileUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthUserEntity>> call({String? role}) {
    return _repository.getProfile(role: role);
  }
}
