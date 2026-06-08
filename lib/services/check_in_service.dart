import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/check_in_model.dart';
import '../models/destination_model.dart';

class CheckInService {
  CheckInService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const double maxDistanceKm = 5;

  CollectionReference<Map<String, dynamic>> get _checkIns =>
      _firestore.collection('checkIns');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<List<CheckInModel>> getMyCheckIns(String userId) {
    if (userId.trim().isEmpty) return Stream.value(const []);

    return _checkIns.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final items = snapshot.docs.map(CheckInModel.fromFirestore).toList();
      items.sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
      return items;
    });
  }

  Future<bool> hasCheckedInToday(String userId, String destinationId) async {
    if (userId.isEmpty || destinationId.isEmpty) return false;

    final startOfDay = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    final snapshot = await _checkIns
        .where('userId', isEqualTo: userId)
        .where('destinationId', isEqualTo: destinationId)
        .get();

    for (final doc in snapshot.docs) {
      final checkIn = CheckInModel.fromFirestore(doc);
      final createdAt = checkIn.createdAt;
      if (createdAt != null && !createdAt.isBefore(startOfDay)) {
        return true;
      }
    }
    return false;
  }

  Future<void> checkIn({
    required String userId,
    required DestinationModel destination,
    required double userLatitude,
    required double userLongitude,
    required double distanceKm,
  }) async {
    if (userId.trim().isEmpty) {
      throw Exception('Vui lòng đăng nhập');
    }
    if (destination.latitude == 0 && destination.longitude == 0) {
      throw Exception('Địa danh chưa có tọa độ để check-in');
    }
    if (distanceKm > maxDistanceKm) {
      throw Exception(
        'Bạn đang cách địa danh ${distanceKm.toStringAsFixed(1)} km '
        '(tối đa $maxDistanceKm km). '
        'Đặt vị trí emulator gần tọa độ địa danh '
        '(${destination.latitude}, ${destination.longitude}) '
        'hoặc nhờ admin cập nhật latitude/longitude trên Firestore.',
      );
    }

    final alreadyCheckedIn = await hasCheckedInToday(userId, destination.id);
    if (alreadyCheckedIn) {
      throw Exception('Bạn đã check-in địa danh này hôm nay');
    }

    final doc = _checkIns.doc();
    final model = CheckInModel(
      id: doc.id,
      userId: userId,
      destinationId: destination.id,
      destinationName: destination.name,
      latitude: userLatitude,
      longitude: userLongitude,
      distanceKm: distanceKm,
    );

    final userRef = _users.doc(userId);
    await _firestore.runTransaction((transaction) async {
      transaction.set(doc, model.toFirestore());
      transaction.set(userRef, {
        'checkInCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }
}
