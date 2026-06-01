class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;
  final String bio;
  final int reviewCount;
  final int checkInCount;
  final int likeCount;
  final String role; // 'user', 'admin', 'staff'
  final String status; // 'active', 'locked'

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl = '',
    this.bio = '',
    this.reviewCount = 0,
    this.checkInCount = 0,
    this.likeCount = 0,
    this.role = 'user',
    this.status = 'active',
  });

  UserModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    String? bio,
    String? role,
    String? status,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      reviewCount: reviewCount,
      checkInCount: checkInCount,
      likeCount: likeCount,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }
}
