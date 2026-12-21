import '../../../../core/error/api_result.dart';
import '../repositories/auth_repository.dart';

class SendOtpUseCase {
  const SendOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<void>> call(String phone) => _repository.sendOtp(phone);
}
