/// FLUTTER_APP_SPEC.md §9 — Cash on Delivery works today (it needs no
/// gateway, just an order record); Online is shown but disabled since the
/// backend has no payment gateway integration at all
/// (docs/backend_api_map.md §3/§6a).
enum PaymentMethod {
  cod('cod', 'Cash on Delivery'),
  online('online', 'Online Payment');

  const PaymentMethod(this.apiValue, this.label);

  final String apiValue;
  final String label;
}
