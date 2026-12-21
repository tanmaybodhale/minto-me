import '../../../../core/error/api_result.dart';
import '../entities/address_entity.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({required String uid, String? name, AddressEntity? address}) =>
      _repository.updateProfile(uid: uid, name: name, address: address);
}
