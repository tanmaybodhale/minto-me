import 'package:flutter/foundation.dart';

import '../../domain/entities/payment_method.dart';
import '../../domain/usecases/process_payment_usecase.dart';

/// Selected payment method (static state only for MVP, per
/// FLUTTER_APP_SPEC.md §7/§9).
class PaymentProvider extends ChangeNotifier {
  PaymentProvider({required ProcessPaymentUseCase processPaymentUseCase}) : _processPayment = processPaymentUseCase;

  final ProcessPaymentUseCase _processPayment;

  PaymentMethod _selectedMethod = PaymentMethod.cod;
  PaymentMethod get selectedMethod => _selectedMethod;

  void selectMethod(PaymentMethod method) {
    _selectedMethod = method;
    notifyListeners();
  }

  String? lastError;

  Future<bool> process(num amount) async {
    final result = await _processPayment(method: _selectedMethod, amount: amount);
    return result.when(
      success: (_) {
        lastError = null;
        return true;
      },
      failure: (f) {
        lastError = f.message;
        return false;
      },
    );
  }
}
