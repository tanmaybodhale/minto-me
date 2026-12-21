import 'dart:convert';

import '../../domain/entities/user_entity.dart';
import 'address_model.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.name,
    required super.phone,
    super.email,
    super.role = 'customer',
    super.address,
    super.addresses = const [],
    super.wishlist = const [],
  });

  /// Matches USER_PUBLIC_FIELDS response shape exactly — see
  /// docs/backend_api_map.md §1. Login/signup responses omit `addresses`
  /// (only `address`), so it safely defaults to empty there.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final addressesJson = json['addresses'] as List<dynamic>?;
    return UserModel(
      uid: json['uid'] as String,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String?,
      role: json['role'] as String? ?? 'customer',
      address: json['address'] != null
          ? AddressModel.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      addresses: addressesJson
              ?.map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      wishlist: (json['wishlist'] as List<dynamic>?)?.cast<String>() ?? const [],
    );
  }

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
        uid: entity.uid,
        name: entity.name,
        phone: entity.phone,
        email: entity.email,
        role: entity.role,
        address: entity.address,
        addresses: entity.addresses,
        wishlist: entity.wishlist,
      );

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      if (email != null) 'email': email,
      'role': role,
      if (address != null) 'address': AddressModel.fromEntity(address!).toJson(),
      'addresses': addresses.map((a) => AddressModel.fromEntity(a).toJson()).toList(),
      'wishlist': wishlist,
    };
  }

  String toRawJson() => jsonEncode(toJson());

  static UserModel fromRawJson(String source) => UserModel.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
