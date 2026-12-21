import '../../domain/entities/address_entity.dart';

class AddressModel extends AddressEntity {
  const AddressModel({
    super.label = 'Home',
    required super.street,
    super.area,
    required super.city,
    required super.state,
    super.pincode,
    super.lat,
    super.lng,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>?;
    return AddressModel(
      label: json['label'] as String? ?? 'Home',
      street: json['street'] as String? ?? '',
      area: json['area'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      pincode: json['pincode'] as String?,
      lat: (location?['lat'] as num?)?.toDouble(),
      lng: (location?['lng'] as num?)?.toDouble(),
    );
  }

  factory AddressModel.fromEntity(AddressEntity entity) => AddressModel(
        label: entity.label,
        street: entity.street,
        area: entity.area,
        city: entity.city,
        state: entity.state,
        pincode: entity.pincode,
        lat: entity.lat,
        lng: entity.lng,
      );

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'street': street,
      if (area != null) 'area': area,
      'city': city,
      'state': state,
      if (pincode != null) 'pincode': pincode,
      if (lat != null && lng != null) 'location': {'lat': lat, 'lng': lng},
    };
  }
}
