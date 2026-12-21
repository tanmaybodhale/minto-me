import '../../../../core/error/api_result.dart';
import '../entities/address_entity.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignupUseCase {
  const SignupUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({
    required String name,
    required String phone,
    String? email,
    required String password,
    AddressEntity? address,
  }) {
    return _repository.signup(
      name: name,
      phone: phone,
      email: email,
      password: password,
      address: address,
    );
  }
}
