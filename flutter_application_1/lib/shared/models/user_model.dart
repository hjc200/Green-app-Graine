import '../utils/json_utils.dart';

enum UserRole {
  farmer,
  buyer;

  /// Valeur stockée dans la base : 'farmer' ou 'buyer'.
  String get value => name;

  static UserRole fromValue(String? value) => UserRole.values.firstWhere(
        (r) => r.name == value,
        orElse: () => UserRole.farmer,
      );
}

class UserModel {
  final String id;
  final String fullName;
  final String? phone;
  final UserRole role;
  final String? regionId;
  final String? avatarUrl;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    this.phone,
    this.role = UserRole.farmer,
    this.regionId,
    this.avatarUrl,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        fullName: (json['full_name'] as String?) ?? '',
        phone: json['phone'] as String?,
        role: UserRole.fromValue(json['role'] as String?),
        regionId: json['region_id'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        createdAt: parseDate(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'phone': phone,
        'role': role.value,
        'region_id': regionId,
        'avatar_url': avatarUrl,
      };

  UserModel copyWith({
    String? fullName,
    String? phone,
    UserRole? role,
    String? regionId,
    String? avatarUrl,
  }) =>
      UserModel(
        id: id,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        role: role ?? this.role,
        regionId: regionId ?? this.regionId,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        createdAt: createdAt,
      );
}
