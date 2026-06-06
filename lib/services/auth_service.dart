import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import '../utils/contact_normalizer.dart';

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
    : _auth = firebaseAuth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  User? get currentFirebaseUser => _auth.currentUser;

  Future<UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) {
    return _auth.signInWithEmailAndPassword(
      email: ContactNormalizer.normalizeEmail(email),
      password: password,
    );
  }

  Future<UserModel> loginWithEmailPassword(
    String email,
    String password,
  ) async {
    final credential = await signInWithEmailPassword(email, password);
    final user = credential.user ?? _auth.currentUser;
    if (user == null) {
      throw Exception('Không tìm thấy tài khoản Firebase');
    }

    await user.reload();
    final currentUser = _auth.currentUser ?? user;
    var appUser =
        await getUserByUid(currentUser.uid) ??
        await getUserByEmail(currentUser.email ?? email);
    if (appUser == null) {
      await signOut();
      throw Exception('Không tìm thấy hồ sơ người dùng');
    }

    await _throwIfUserCannotLogin(appUser);

    await _users.doc(appUser.id).set({
      'emailVerified': currentUser.emailVerified,
      'authProviders': FieldValue.arrayUnion(['password']),
      'lastLoginAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    appUser = await getUserByUid(appUser.id) ?? appUser;
    return appUser.copyWith(emailVerified: currentUser.emailVerified);
  }

  Future<UserModel> signInWithEmailOrPhoneAndPassword(
    String identifier,
    String password,
  ) async {
    final value = identifier.trim();
    if (value.isEmpty) {
      throw Exception('Vui lòng nhập email hoặc số điện thoại');
    }

    final email = value.contains('@')
        ? ContactNormalizer.normalizeEmail(value)
        : await _emailFromPhone(value);
    return loginWithEmailPassword(email, password);
  }

  Future<UserCredential> registerWithEmailPassword(
    String email,
    String password,
  ) {
    return _auth.createUserWithEmailAndPassword(
      email: ContactNormalizer.normalizeEmail(email),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmailAndPhone({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    final normalizedEmail = ContactNormalizer.normalizeEmail(email);
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    if (!ContactNormalizer.isValidEmail(normalizedEmail)) {
      throw Exception('Email không hợp lệ');
    }
    if (!ContactNormalizer.isValidVietnamPhone(normalizedPhone)) {
      throw Exception('Số điện thoại không hợp lệ');
    }
    if (await getUserByPhoneOrNull(normalizedPhone) != null) {
      throw Exception('Số điện thoại này đã được sử dụng');
    }
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw Exception('Không thể tạo tài khoản');
    }

    await user.updateDisplayName(fullName.trim());
    await user.sendEmailVerification();

    await _users.doc(user.uid).set({
      'uid': user.uid,
      'id': user.uid,
      'email': normalizedEmail,
      'phone': normalizedPhone,
      'fullName': fullName.trim(),
      'avatarUrl': '',
      'bio': '',
      'role': 'user',
      'status': 'active',
      'emailVerified': user.emailVerified,
      'phoneVerified': false,
      'authProviders': ['password'],
      'reviewCount': 0,
      'checkInCount': 0,
      'likeCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return credential;
  }

  Future<void> signOut() {
    return _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(
      email: ContactNormalizer.normalizeEmail(email),
    );
  }

  Future<void> sendEmailVerificationToCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Vui lòng đăng nhập để xác minh email');
    }
    await user.sendEmailVerification();
  }

  Future<bool> reloadCurrentUserAndCheckEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Vui lòng đăng nhập để kiểm tra email');
    }

    await user.reload();
    final currentUser = _auth.currentUser ?? user;
    final verified = currentUser.emailVerified;
    await _users.doc(currentUser.uid).set({
      'emailVerified': verified,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return verified;
  }

  Future<void> startPhoneVerification({
    required String phone,
    required void Function(PhoneAuthCredential credential)
    verificationCompleted,
    required void Function(FirebaseAuthException error) verificationFailed,
    required void Function(String verificationId, int? resendToken) codeSent,
    required void Function(String verificationId) codeAutoRetrievalTimeout,
    int? forceResendingToken,
  }) {
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    return _auth.verifyPhoneNumber(
      phoneNumber: normalizedPhone,
      forceResendingToken: forceResendingToken,
      verificationCompleted: verificationCompleted,
      verificationFailed: verificationFailed,
      codeSent: codeSent,
      codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
    );
  }

  Future<UserModel> getUserByPhone(String phone) async {
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    var snapshot = await _users
        .where('phone', isEqualTo: normalizedPhone)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) {
      for (final candidate in ContactNormalizer.phoneLookupCandidates(phone)) {
        snapshot = await _users
            .where('phone', isEqualTo: candidate)
            .limit(1)
            .get();
        if (snapshot.docs.isNotEmpty) break;
      }
    }
    if (snapshot.docs.isEmpty) {
      throw Exception('Không tìm thấy tài khoản với số điện thoại này');
    }
    return UserModel.fromFirestore(snapshot.docs.first);
  }

  Future<UserModel?> getUserByPhoneOrNull(String phone) async {
    try {
      return await getUserByPhone(phone);
    } catch (_) {
      return null;
    }
  }

  Future<void> verifyPhoneOtpForPasswordReset({
    required String verificationId,
    required String smsCode,
    required String expectedUid,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user ?? _auth.currentUser;
    if (user == null || user.uid != expectedUid) {
      await signOut();
      throw Exception('Số điện thoại không thuộc tài khoản này');
    }
  }

  Future<void> updatePasswordAfterPhoneReset(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Phiên xác thực đã hết hạn. Vui lòng xác minh OTP lại.');
    }
    await user.updatePassword(newPassword);
    await signOut();
  }

  Future<void> linkPhoneCredentialToCurrentUser({
    required String verificationId,
    required String smsCode,
    required String phone,
  }) async {
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    return linkPhoneAuthCredentialToCurrentUser(
      credential: credential,
      phone: normalizedPhone,
    );
  }

  Future<void> linkPhoneAuthCredentialToCurrentUser({
    required PhoneAuthCredential credential,
    required String phone,
  }) async {
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Vui lòng đăng nhập để liên kết số điện thoại');
    }

    try {
      await user.linkWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'provider-already-linked') rethrow;
    }

    await _users.doc(user.uid).set({
      'phone': normalizedPhone,
      'phoneVerified': true,
      'authProviders': FieldValue.arrayUnion(['phone']),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserModel> loginWithPhoneOtp({
    required String verificationId,
    required String smsCode,
    required String phone,
  }) async {
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    return loginWithPhoneCredential(
      credential: credential,
      phone: normalizedPhone,
    );
  }

  Future<UserModel> loginWithPhoneCredential({
    required PhoneAuthCredential credential,
    required String phone,
  }) async {
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user ?? _auth.currentUser;
    if (user == null) {
      throw Exception('Không thể đăng nhập bằng số điện thoại');
    }

    var appUser = await getUserByUid(user.uid);
    if (appUser == null) {
      await _users.doc(user.uid).set({
        'uid': user.uid,
        'id': user.uid,
        'phone': normalizedPhone,
        'email': user.email ?? '',
        'fullName': user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : 'Người dùng',
        'avatarUrl': user.photoURL ?? '',
        'bio': '',
        'role': 'user',
        'status': 'active',
        'emailVerified': user.emailVerified,
        'phoneVerified': true,
        'authProviders': ['phone'],
        'reviewCount': 0,
        'checkInCount': 0,
        'likeCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      appUser = await getUserByUid(user.uid);
    }

    if (appUser == null) {
      await signOut();
      throw Exception('Không tìm thấy hồ sơ người dùng');
    }

    await _throwIfUserCannotLogin(appUser);

    await _users.doc(appUser.id).set({
      'phone': normalizedPhone,
      'phoneVerified': true,
      'emailVerified': user.emailVerified,
      'authProviders': FieldValue.arrayUnion(['phone']),
      'lastLoginAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    appUser = await getUserByUid(appUser.id) ?? appUser;
    return appUser.copyWith(
      phone: normalizedPhone,
      phoneVerified: true,
      emailVerified: user.emailVerified,
    );
  }

  Future<UserModel?> getCurrentAppUser() async {
    final user = currentFirebaseUser;
    if (user == null) return null;

    final byUid = await getUserByUid(user.uid);
    if (byUid != null) return byUid;

    final email = user.email;
    if (email == null || email.trim().isEmpty) return null;
    return getUserByEmail(email);
  }

  Stream<UserModel?> currentAppUserStream() {
    final user = currentFirebaseUser;
    if (user == null) return Stream.value(null);

    return _users.doc(user.uid).snapshots().asyncMap((doc) async {
      if (doc.exists) return UserModel.fromFirestore(doc);

      final email = user.email;
      if (email == null || email.trim().isEmpty) return null;
      return getUserByEmail(email);
    });
  }

  Future<UserModel?> getOrCreateCurrentAppUser() async {
    final user = currentFirebaseUser;
    if (user == null) return null;

    final existing = await getUserByUid(user.uid);
    if (existing != null) return existing;

    final email = ContactNormalizer.normalizeEmail(user.email ?? '');
    if (email.isNotEmpty) {
      final byEmail = await getUserByEmail(email);
      if (byEmail != null) return byEmail;
    }

    final displayName = user.displayName?.trim() ?? '';
    await _users.doc(user.uid).set({
      'uid': user.uid,
      'id': user.uid,
      'fullName': displayName.isNotEmpty ? displayName : _nameFromEmail(email),
      'email': email,
      'phone': user.phoneNumber == null
          ? ''
          : ContactNormalizer.normalizeVietnamPhone(user.phoneNumber!),
      'avatarUrl': user.photoURL ?? '',
      'bio': '',
      'reviewCount': 0,
      'checkInCount': 0,
      'likeCount': 0,
      'role': 'user',
      'status': 'active',
      'emailVerified': user.emailVerified,
      'phoneVerified': user.phoneNumber?.isNotEmpty == true,
      'authProviders': _providersFromFirebaseUser(user),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return getUserByUid(user.uid);
  }

  Future<void> createUserProfile({
    required String uid,
    required String email,
    String fullName = '',
    String phone = '',
  }) {
    final normalizedEmail = ContactNormalizer.normalizeEmail(email);
    final normalizedPhone = phone.trim().isEmpty
        ? ''
        : ContactNormalizer.normalizeVietnamPhone(phone);
    return _users.doc(uid).set({
      'uid': uid,
      'id': uid,
      'fullName': fullName.trim().isNotEmpty
          ? fullName.trim()
          : _nameFromEmail(normalizedEmail),
      'email': normalizedEmail,
      'phone': normalizedPhone,
      'avatarUrl': '',
      'bio': '',
      'reviewCount': 0,
      'checkInCount': 0,
      'likeCount': 0,
      'role': 'user',
      'status': 'active',
      'emailVerified': currentFirebaseUser?.emailVerified ?? false,
      'phoneVerified': false,
      'authProviders': ['password'],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserModel?> getUserByUid(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final normalizedEmail = ContactNormalizer.normalizeEmail(email);
    final byEmail = await _users
        .where('email', isEqualTo: normalizedEmail)
        .limit(1)
        .get();
    if (byEmail.docs.isNotEmpty) {
      return UserModel.fromFirestore(byEmail.docs.first);
    }

    final byLegacyEmail = await _users
        .where('e-mail', isEqualTo: normalizedEmail)
        .limit(1)
        .get();
    if (byLegacyEmail.docs.isNotEmpty) {
      return UserModel.fromFirestore(byLegacyEmail.docs.first);
    }

    return null;
  }

  Future<String> _emailFromPhone(String phone) async {
    final normalizedPhone = ContactNormalizer.normalizeVietnamPhone(phone);
    if (!ContactNormalizer.isValidVietnamPhone(normalizedPhone)) {
      throw Exception('Số điện thoại phải dùng định dạng +84...');
    }
    final user = await getUserByPhone(normalizedPhone);
    final email = user.email.trim();
    if (email.isEmpty) {
      throw Exception('Tài khoản này chưa có email để đăng nhập bằng mật khẩu');
    }
    return email;
  }

  Future<void> updateLastLogin(String uid) {
    return _users.doc(uid).update({
      'lastLoginAt': FieldValue.serverTimestamp(),
    });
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
      'authProviders': FieldValue.arrayUnion([provider]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _throwIfUserCannotLogin(UserModel appUser) async {
    final status = appUser.status.trim().toLowerCase();
    if (status == 'locked' || status == 'banned') {
      await signOut();
      throw Exception('Tài khoản đã bị khóa');
    }
    if (status != 'active') {
      await signOut();
      throw Exception('Trạng thái tài khoản không hợp lệ');
    }
  }

  String _nameFromEmail(String email) {
    if (email.trim().isEmpty) return 'Người dùng';
    return email.split('@').first;
  }

  List<String> _providersFromFirebaseUser(User user) {
    final providers = user.providerData.map((info) {
      if (info.providerId == 'password') return 'password';
      if (info.providerId == 'phone') return 'phone';
      return info.providerId;
    }).toSet();
    if (providers.isEmpty && user.phoneNumber?.isNotEmpty == true) {
      providers.add('phone');
    }
    if (providers.isEmpty && user.email?.isNotEmpty == true) {
      providers.add('password');
    }
    return providers.toList();
  }
}
