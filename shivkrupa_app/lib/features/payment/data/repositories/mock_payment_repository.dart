import '../../../../core/error/api_result.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/repositories/payment_repository.dart';

/// The only mocked piece of the checkout flow — FLUTTER_APP_SPEC.md §9.
/// COD needs no actual payment processing (money changes hands on
/// delivery), so it "succeeds" trivially; Online fails with a clear
/// message since there is no real gateway to call
/// (docs/backend_api_map.md §3/§6a). Swap this class for a real gateway
/// implementation later — nothing else in the app needs to change.
class MockPaymentRepository implements PaymentRepository {
  const MockPaymentRepository();

  @override
  Future<ApiResult<PaymentResultEntity>> processPayment({
    required PaymentMethod method,
    required num amount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (method == PaymentMethod.cod) {
      return ApiSuccess(PaymentResultEntity(success: true, referenceId: 'COD-${DateTime.now().millisecondsSinceEpoch}'));
    }

    return const ApiFailure(ServerFailure('Online payment is coming soon — please choose Cash on Delivery for now.'));
  }
}
