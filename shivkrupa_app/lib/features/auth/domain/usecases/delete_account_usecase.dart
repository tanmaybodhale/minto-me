import '../../../../core/error/api_result.dart';
import '../repositories/auth_repository.dart';

class DeleteAccountUseCase {
  const DeleteAccountUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<void>> call(String uid) => _repository.deleteAccount(uid);
}
