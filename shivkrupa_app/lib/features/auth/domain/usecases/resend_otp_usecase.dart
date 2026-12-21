import '../../../../core/error/api_result.dart';
import '../repositories/auth_repository.dart';

class ResendOtpUseCase {
  const ResendOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<ApiResult<void>> call(String phone) => _repository.resendOtp(phone);
}
