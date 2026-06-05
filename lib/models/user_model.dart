import 'package:cloud_firestore/cloud_firestore.dart';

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
  final bool emailVerified;
  final bool phoneVerified;
  final List<String> authProviders;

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
    this.emailVerified = false,
    this.phoneVerified = false,
    this.authProviders = const [],
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};

    return UserModel(
      id: doc.id,
      fullName: _stringFrom(data['fullName']),
      email: _stringFrom(data['email'] ?? data['e-mail']),
      phone: _stringFrom(data['phone']),
      avatarUrl: _stringFrom(data['avatarUrl']),
      bio: _stringFrom(data['bio']),
      reviewCount: _intFrom(data['reviewCount']),
      checkInCount: _intFrom(data['checkInCount']),
      likeCount: _intFrom(data['likeCount']),
      role: _stringFrom(data['role'], fallback: 'user'),
      status: _stringFrom(data['status'], fallback: 'active'),
      emailVerified: _boolFrom(data['emailVerified']),
      phoneVerified: _boolFrom(data['phoneVerified']),
      authProviders: _stringListFrom(data['authProviders']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': id,
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'reviewCount': reviewCount,
      'checkInCount': checkInCount,
      'likeCount': likeCount,
      'role': role,
      'status': status,
      'emailVerified': emailVerified,
      'phoneVerified': phoneVerified,
      'authProviders': authProviders,
    };
  }

  static String _stringFrom(dynamic value, {String fallback = ''}) {
    return value == null ? fallback : value.toString();
  }

  static int _intFrom(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static bool _boolFrom(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  static List<String> _stringListFrom(dynamic value) {
    if (value is Iterable) {
      return value.map((item) => item.toString()).toList();
    }
    return const [];
  }

  UserModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    String? bio,
    String? role,
    String? status,
    bool? emailVerified,
    bool? phoneVerified,
    List<String>? authProviders,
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
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      authProviders: authProviders ?? this.authProviders,
    );
  }
}
