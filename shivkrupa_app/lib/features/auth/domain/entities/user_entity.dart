import 'address_entity.dart';

/// Matches `USER_PUBLIC_FIELDS` in the backend (`src/routes/auth.ts`):
/// 'uid name phone email role joinedAt address addresses wishlist'.
/// Note: the backend's login/signup responses omit `addresses` (only the
/// single `address`) even though `verifyOtp`/profile-update include it —
/// so [addresses] may be empty right after login/signup until it's
/// refreshed. No password/token field exists client-side — see
/// docs/backend_api_map.md §1/§6b.
class UserEntity {
  const UserEntity({
    required this.uid,
    required this.name,
    required this.phone,
    this.email,
    this.role = 'customer',
    this.address,
    this.addresses = const [],
    this.wishlist = const [],
  });

  final String uid;
  final String name;
  final String phone;
  final String? email;
  final String role;
  final AddressEntity? address;
  final List<AddressEntity> addresses;
  final List<String> wishlist;

  UserEntity copyWith({
    String? name,
    String? email,
    AddressEntity? address,
    List<AddressEntity>? addresses,
    List<String>? wishlist,
  }) {
    return UserEntity(
      uid: uid,
      name: name ?? this.name,
      phone: phone,
      email: email ?? this.email,
      role: role,
      address: address ?? this.address,
      addresses: addresses ?? this.addresses,
      wishlist: wishlist ?? this.wishlist,
    );
  }
}
