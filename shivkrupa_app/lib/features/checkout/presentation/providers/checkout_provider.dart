import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/address_entity.dart';

/// Ephemeral in-flight checkout state (selected delivery address) shared
/// between the Checkout and Payment screens. Not persisted — it's UI flow
/// state, not domain data.
class CheckoutProvider extends ChangeNotifier {
  AddressEntity? _selectedAddress;
  AddressEntity? get selectedAddress => _selectedAddress;

  void selectAddress(AddressEntity address) {
    _selectedAddress = address;
    notifyListeners();
  }

  void reset() {
    _selectedAddress = null;
    notifyListeners();
  }
}
