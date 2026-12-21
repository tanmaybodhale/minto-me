import '../../../../core/error/api_result.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({required String id, required String password}) =>
      _repository.login(id: id, password: password);
}
