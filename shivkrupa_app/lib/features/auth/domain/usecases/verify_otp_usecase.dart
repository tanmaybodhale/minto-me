import '../../../../core/error/api_result.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUseCase {
  const VerifyOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<OtpVerifyResultEntity>> call(String phone, String otp) =>
      _repository.verifyOtp(phone, otp);
}
