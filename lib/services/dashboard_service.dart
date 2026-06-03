import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardStats {
  final int totalUsers;
  final int totalDestinations;
  final int totalReviews;
  final int pendingReports;
  final int totalItineraries;

  const DashboardStats({
    this.totalUsers = 0,
    this.totalDestinations = 0,
    this.totalReviews = 0,
    this.pendingReports = 0,
    this.totalItineraries = 0,
  });
}

class DashboardService {
  DashboardService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<DashboardStats> getDashboardStats() async {
    final results = await Future.wait<int>([
      _countCollection('users'),
      _countCollection('destinations'),
      _countCollection('reviews'),
      _countPendingReports(),
      _countCollection('itineraries'),
    ]);

    return DashboardStats(
      totalUsers: results[0],
      totalDestinations: results[1],
      totalReviews: results[2],
      pendingReports: results[3],
      totalItineraries: results[4],
    );
  }

  Future<int> _countCollection(String collection) async {
    try {
      final snapshot = await _firestore.collection(collection).get();
      return snapshot.docs.length;
    } catch (_) {
      return 0;
    }
  }

  Future<int> _countPendingReports() async {
    try {
      final snapshot = await _firestore
          .collection('reports')
          .where('status', isEqualTo: 'pending')
          .get();
      return snapshot.docs.length;
    } catch (_) {
      return 0;
    }
  }
}
