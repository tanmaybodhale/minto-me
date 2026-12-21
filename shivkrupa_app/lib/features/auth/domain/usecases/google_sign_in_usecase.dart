import '../../../../core/error/api_result.dart';
import '../repositories/auth_repository.dart';

class GoogleSignInUseCase {
  const GoogleSignInUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<GoogleSignInResultEntity>> call() => _repository.signInWithGoogle();
}
