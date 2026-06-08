import 'package:cloud_firestore/cloud_firestore.dart';

class CheckInModel {
  final String id;
  final String userId;
  final String destinationId;
  final String destinationName;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final DateTime? createdAt;
  final String timeAgo;

  const CheckInModel({
    required this.id,
    required this.userId,
    required this.destinationId,
    required this.destinationName,
    this.latitude = 0,
    this.longitude = 0,
    this.distanceKm = 0,
    this.createdAt,
    this.timeAgo = '',
  });

  factory CheckInModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};
    final createdAt = _dateTimeFrom(data['createdAt']);

    return CheckInModel(
      id: doc.id,
      userId: _stringFrom(data['userId']),
      destinationId: _stringFrom(data['destinationId']),
      destinationName: _stringFrom(data['destinationName']),
      latitude: _doubleFrom(data['latitude']),
      longitude: _doubleFrom(data['longitude']),
      distanceKm: _doubleFrom(data['distanceKm']),
      createdAt: createdAt,
      timeAgo: _timeAgo(createdAt),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'checkInId': id,
      'userId': userId,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'latitude': latitude,
      'longitude': longitude,
      'distanceKm': distanceKm,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  static String _stringFrom(dynamic value, {String fallback = ''}) {
    return value == null ? fallback : value.toString();
  }

  static double _doubleFrom(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _dateTimeFrom(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static String _timeAgo(DateTime? value) {
    if (value == null) return '';
    final diff = DateTime.now().difference(value);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
    if (diff.inDays < 1) return '${diff.inHours} giờ trước';
    if (diff.inDays < 30) return '${diff.inDays} ngày trước';
    return '${(diff.inDays / 30).floor()} tháng trước';
  }
}
