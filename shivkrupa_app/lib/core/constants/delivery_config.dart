/// The backend has zero representation of a free-delivery threshold or
/// delivery fee — `delivery` on an order is just whatever number the
/// client sends (docs/backend_api_map.md §3/§6h). These are UI-only
/// constants for now, per FLUTTER_APP_SPEC.md §5.4/§13.
class DeliveryConfig {
  const DeliveryConfig._();

  static const num freeDeliveryThreshold = 99;
  static const num deliveryFee = 30;
}
