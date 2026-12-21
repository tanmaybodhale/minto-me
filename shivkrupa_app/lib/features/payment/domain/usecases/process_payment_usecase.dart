import '../../../../core/error/api_result.dart';
import '../entities/payment_method.dart';
import '../repositories/payment_repository.dart';

class ProcessPaymentUseCase {
  const ProcessPaymentUseCase(this._repository);
  final PaymentRepository _repository;

  Future<ApiResult<PaymentResultEntity>> call({required PaymentMethod method, required num amount}) {
    return _repository.processPayment(method: method, amount: amount);
  }
}
