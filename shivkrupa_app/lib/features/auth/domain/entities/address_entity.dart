/// Matches the embedded `Address` sub-schema on `User` — no own collection,
/// no `country` field, no pincode format validation server-side.
/// See docs/backend_api_map.md §5.
class AddressEntity {
  const AddressEntity({
    this.label = 'Home',
    required this.street,
    this.area,
    required this.city,
    required this.state,
    this.pincode,
    this.lat,
    this.lng,
  });

  final String label;
  final String street;
  final String? area;
  final String city;
  final String state;
  final String? pincode;
  final double? lat;
  final double? lng;

  AddressEntity copyWith({
    String? label,
    String? street,
    String? area,
    String? city,
    String? state,
    String? pincode,
  }) {
    return AddressEntity(
      label: label ?? this.label,
      street: street ?? this.street,
      area: area ?? this.area,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      lat: lat,
      lng: lng,
    );
  }
}
