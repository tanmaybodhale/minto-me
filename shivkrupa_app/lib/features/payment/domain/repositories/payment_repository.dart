import '../../../../core/error/api_result.dart';
import '../entities/payment_method.dart';

class PaymentResultEntity {
  const PaymentResultEntity({required this.success, this.referenceId});
  final bool success;
  final String? referenceId;
}

/// Isolated per FLUTTER_APP_SPEC.md §9 — this is the one piece of the
/// checkout flow that's genuinely mocked, because the backend has no
/// payment gateway at all (docs/backend_api_map.md §3/§6a). When real
/// payment integration is built, only [MockPaymentRepository] needs to be
/// swapped for a real implementation — nothing above this interface
/// changes.
abstract class PaymentRepository {
  Future<ApiResult<PaymentResultEntity>> processPayment({
    required PaymentMethod method,
    required num amount,
  });
}
