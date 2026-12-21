import '../../../../core/error/api_result.dart';
import '../entities/address_entity.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Groups the three address-book actions (add/replace, delete) used
/// together by the address management screen (checkout + profile).
class ManageAddressesUseCase {
  const ManageAddressesUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> addOrReplace({
    required String uid,
    required AddressEntity address,
    int? index,
  }) {
    return _repository.addOrReplaceAddress(uid: uid, address: address, index: index);
  }

  Future<ApiResult<UserEntity>> delete({required String uid, required int index}) {
    return _repository.deleteAddress(uid: uid, index: index);
  }
}
