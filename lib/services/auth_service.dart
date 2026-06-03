import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
    : _auth = firebaseAuth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentFirebaseUser => _auth.currentUser;

  Future<UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmailPassword(
    String email,
    String password,
  ) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() {
    return _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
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

    return _firestore.collection('users').doc(user.uid).snapshots().asyncMap((
      doc,
    ) async {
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

    final email = user.email?.trim().toLowerCase() ?? '';
    if (email.isNotEmpty) {
      final byEmail = await getUserByEmail(email);
      if (byEmail != null) return byEmail;
    }

    final displayName = user.displayName?.trim() ?? '';
    final userRef = _firestore.collection('users').doc(user.uid);
    await userRef.set({
      'uid': user.uid,
      'id': user.uid,
      'fullName': displayName.isNotEmpty ? displayName : email.split('@').first,
      'email': email,
      'phone': user.phoneNumber ?? '',
      'avatarUrl': user.photoURL ?? '',
      'bio': '',
      'reviewCount': 0,
      'checkInCount': 0,
      'likeCount': 0,
      'role': 'user',
      'status': 'active',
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
    final normalizedEmail = email.trim().toLowerCase();
    return _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'id': uid,
      'fullName': fullName.trim().isNotEmpty
          ? fullName.trim()
          : normalizedEmail.split('@').first,
      'email': normalizedEmail,
      'phone': phone.trim(),
      'avatarUrl': '',
      'bio': '',
      'reviewCount': 0,
      'checkInCount': 0,
      'likeCount': 0,
      'role': 'user',
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserModel?> getUserByUid(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final byEmail = await _firestore
        .collection('users')
        .where('email', isEqualTo: normalizedEmail)
        .limit(1)
        .get();
    if (byEmail.docs.isNotEmpty) {
      return UserModel.fromFirestore(byEmail.docs.first);
    }

    final byLegacyEmail = await _firestore
        .collection('users')
        .where('e-mail', isEqualTo: normalizedEmail)
        .limit(1)
        .get();
    if (byLegacyEmail.docs.isNotEmpty) {
      return UserModel.fromFirestore(byLegacyEmail.docs.first);
    }

    return null;
  }

  Future<void> updateLastLogin(String uid) {
    return _firestore.collection('users').doc(uid).update({
      'lastLoginAt': FieldValue.serverTimestamp(),
    });
  }
}
