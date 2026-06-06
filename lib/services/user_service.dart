import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/notification_model.dart';
import '../models/user_model.dart';
import '../utils/contact_normalizer.dart';
import 'notification_service.dart';

class UserService {
  UserService({FirebaseFirestore? firestore, FirebaseAuth? firebaseAuth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<List<UserModel>> getAllUsers() {
    return _users.snapshots().map((snapshot) {
      final users = snapshot.docs.map(UserModel.fromFirestore).toList();
      users.sort((a, b) {
        final roleCompare = _roleWeight(a.role).compareTo(_roleWeight(b.role));
        if (roleCompare != 0) return roleCompare;
        return a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase());
      });
      return users;
    });
  }

  Future<UserModel?> getUserById(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel?> getCurrentUserProfile() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return null;
    return getUserById(currentUser.uid);
  }

  Stream<UserModel?> watchCurrentUserProfile() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value(null);

    return _users.doc(currentUser.uid).snapshots().asyncMap((doc) async {
      if (!doc.exists) return null;
      final user = UserModel.fromFirestore(doc);
      await _syncUserCountersIfNeeded(user);
      return user;
    });
  }

  Future<void> updateCurrentUserProfile({
    required String fullName,
    required String phone,
    required String bio,
    String? avatarUrl,
  }) {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('Vui lòng đăng nhập để cập nhật hồ sơ');
    }

    final normalizedPhone = phone.trim().isEmpty
        ? ''
        : ContactNormalizer.normalizeVietnamPhone(phone);
    final data = <String, dynamic>{
      'uid': currentUser.uid,
      'fullName': fullName.trim(),
      'phone': normalizedPhone,
      'bio': bio.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (avatarUrl != null) {
      data['avatarUrl'] = avatarUrl.trim();
    }

    return _users.doc(currentUser.uid).set(data, SetOptions(merge: true));
  }

  Future<void> updateUserStatus(String uid, String status) async {
    final normalizedStatus = status.trim().toLowerCase();
    if (normalizedStatus != 'active' && normalizedStatus != 'locked') {
      throw Exception('Trạng thái tài khoản không hợp lệ');
    }

    await _users.doc(uid).update({
      'status': normalizedStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    try {
      await NotificationService(firestore: _firestore).createNotification(
        receiverId: uid,
        title: normalizedStatus == 'locked'
            ? 'Tài khoản của bạn đã bị khóa'
            : 'Tài khoản của bạn đã được mở khóa',
        body: normalizedStatus == 'locked'
            ? 'Tài khoản của bạn đã bị khóa bởi quản trị viên.'
            : 'Tài khoản của bạn đã được mở khóa và có thể đăng nhập lại.',
        type: NotificationType.account,
      );
    } catch (_) {}
  }

  Future<void> updateUserRole(String uid, String role) {
    final normalizedRole = role.trim().toLowerCase();
    if (!['user', 'staff', 'admin'].contains(normalizedRole)) {
      throw Exception('Vai trò tài khoản không hợp lệ');
    }
    return _users.doc(uid).update({
      'role': normalizedRole,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data)
      ..removeWhere((key, value) => value == null);
    if (sanitized['email'] != null) {
      sanitized['email'] = ContactNormalizer.normalizeEmail(
        sanitized['email'].toString(),
      );
    }
    if (sanitized['phone'] != null) {
      final phone = sanitized['phone'].toString().trim();
      sanitized['phone'] = phone.isEmpty
          ? ''
          : ContactNormalizer.normalizeVietnamPhone(phone);
    }
    sanitized['updatedAt'] = FieldValue.serverTimestamp();
    return _users.doc(uid).update(sanitized);
  }

  Future<void> createUserDocument({
    required String uid,
    required String email,
    required String fullName,
    String phone = '',
    String role = 'user',
    String status = 'active',
  }) async {
    final normalizedRole = role.trim().toLowerCase();
    final normalizedStatus = status.trim().toLowerCase();
    if (uid.trim().isEmpty) throw Exception('Vui lòng nhập UID Auth');
    if (email.trim().isEmpty) throw Exception('Vui lòng nhập email');
    if (fullName.trim().isEmpty) throw Exception('Vui lòng nhập họ tên');
    if (!['user', 'staff', 'admin'].contains(normalizedRole)) {
      throw Exception('Vai trò tài khoản không hợp lệ');
    }
    if (!['active', 'locked'].contains(normalizedStatus)) {
      throw Exception('Trạng thái tài khoản không hợp lệ');
    }

    final userRef = _users.doc(uid.trim());
    final existing = await userRef.get();
    final normalizedEmail = ContactNormalizer.normalizeEmail(email);
    final normalizedPhone = phone.trim().isEmpty
        ? ''
        : ContactNormalizer.normalizeVietnamPhone(phone);
    if (!ContactNormalizer.isValidEmail(normalizedEmail)) {
      throw Exception('Email không hợp lệ');
    }
    if (phone.trim().isNotEmpty &&
        !ContactNormalizer.isValidVietnamPhone(normalizedPhone)) {
      throw Exception('Số điện thoại không hợp lệ');
    }

    final data = {
      'uid': uid.trim(),
      'email': normalizedEmail,
      'fullName': fullName.trim(),
      'phone': normalizedPhone,
      'avatarUrl': '',
      'bio': '',
      'reviewCount': 0,
      'checkInCount': 0,
      'likeCount': 0,
      'role': normalizedRole,
      'status': normalizedStatus,
      'emailVerified': false,
      'phoneVerified': false,
      'authProviders': ['password'],
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (!existing.exists) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    await userRef.set(data, SetOptions(merge: true));
  }

  Future<void> createStaffProfile({
    required String uid,
    required String email,
    required String fullName,
    String phone = '',
  }) {
    return createUserDocument(
      uid: uid,
      email: email,
      fullName: fullName,
      phone: phone,
      role: 'staff',
      status: 'active',
    );
  }

  Future<void> updateEmailVerified(String uid, bool verified) {
    return _users.doc(uid).set({
      'emailVerified': verified,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updatePhoneVerified(String uid, bool verified) {
    return _users.doc(uid).set({
      'phoneVerified': verified,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> addAuthProvider(String uid, String provider) {
    return _users.doc(uid).set({
      'authProviders': FieldValue.arrayUnion([provider.trim()]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateLastLoginAt(String uid) {
    return _users.doc(uid).set({
      'lastLoginAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _syncUserCountersIfNeeded(UserModel user) async {
    if (user.id.trim().isEmpty) return;

    final reviewsSnapshot = await _firestore
        .collection('reviews')
        .where('userId', isEqualTo: user.id)
        .get();
    final reviewCount = reviewsSnapshot.docs.where((doc) {
      final status = doc.data()['status']?.toString().trim().toLowerCase();
      return status != 'deleted';
    }).length;

    final favoritesSnapshot = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: user.id)
        .get();

    final itinerariesSnapshot = await _firestore
        .collection('itineraries')
        .where('userId', isEqualTo: user.id)
        .get();

    if (reviewCount == user.reviewCount &&
        favoritesSnapshot.docs.length == user.likeCount &&
        itinerariesSnapshot.docs.length == user.checkInCount) {
      return;
    }

    await _users.doc(user.id).set({
      'reviewCount': reviewCount,
      'likeCount': favoritesSnapshot.docs.length,
      'checkInCount': itinerariesSnapshot.docs.length,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  int _roleWeight(String role) {
    switch (role.trim().toLowerCase()) {
      case 'admin':
        return 0;
      case 'staff':
        return 1;
      default:
        return 2;
    }
  }
}
