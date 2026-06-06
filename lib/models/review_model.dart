import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String reviewId;
  final String destinationId;
  final String destinationName;
  final String userId;
  final String userName;
  final String avatarUrl;
  final double rating;
  final String comment;
  final List<String> imageUrls;
  final String status;
  final int reportCount;
  final int likeCount;
  final int dislikeCount;
  final List<String> likedBy;
  final List<String> dislikedBy;
  final String reply;
  final String repliedBy;
  final String repliedByName;
  final DateTime? repliedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String deletedBy;
  final String timeAgo;

  const ReviewModel({
    required this.id,
    String? reviewId,
    this.destinationId = '',
    this.destinationName = '',
    required this.userId,
    required this.userName,
    required this.avatarUrl,
    required this.rating,
    required this.comment,
    this.imageUrls = const [],
    this.status = 'visible',
    this.reportCount = 0,
    this.likeCount = 0,
    this.dislikeCount = 0,
    this.likedBy = const [],
    this.dislikedBy = const [],
    this.reply = '',
    this.repliedBy = '',
    this.repliedByName = '',
    this.repliedAt,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.deletedBy = '',
    String? timeAgo,
  }) : reviewId = reviewId ?? id,
       timeAgo = timeAgo ?? '';

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};
    final createdAt = _dateTimeFrom(data['createdAt']);

    return ReviewModel(
      id: doc.id,
      reviewId: _stringFrom(data['reviewId'], fallback: doc.id),
      destinationId: _stringFrom(data['destinationId']),
      destinationName: _stringFrom(data['destinationName']),
      userId: _stringFrom(data['userId']),
      userName: _stringFrom(data['userName']),
      avatarUrl: _stringFrom(data['avatarUrl']),
      rating: _doubleFrom(data['rating']),
      comment: _stringFrom(data['comment']),
      imageUrls: _stringListFrom(data['imageUrls']),
      status: _stringFrom(data['status'], fallback: 'visible'),
      reportCount: _intFrom(data['reportCount']),
      likeCount: _intFrom(data['likeCount']),
      dislikeCount: _intFrom(data['dislikeCount']),
      likedBy: _stringListFrom(data['likedBy']),
      dislikedBy: _stringListFrom(data['dislikedBy']),
      reply: _stringFrom(data['reply']),
      repliedBy: _stringFrom(data['repliedBy']),
      repliedByName: _stringFrom(data['repliedByName']),
      repliedAt: _dateTimeFrom(data['repliedAt']),
      createdAt: createdAt,
      updatedAt: _dateTimeFrom(data['updatedAt']),
      deletedAt: _dateTimeFrom(data['deletedAt']),
      deletedBy: _stringFrom(data['deletedBy']),
      timeAgo: _timeAgo(createdAt),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'reviewId': reviewId,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'userId': userId,
      'userName': userName,
      'avatarUrl': avatarUrl,
      'rating': rating,
      'comment': comment,
      'imageUrls': imageUrls,
      'status': status,
      'reportCount': reportCount,
      'likeCount': likeCount,
      'dislikeCount': dislikeCount,
      'likedBy': likedBy,
      'dislikedBy': dislikedBy,
      'reply': reply,
      'repliedBy': repliedBy,
      'repliedByName': repliedByName,
      'repliedAt': repliedAt == null ? null : Timestamp.fromDate(repliedAt!),
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': updatedAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
      'deletedAt': deletedAt == null ? null : Timestamp.fromDate(deletedAt!),
      'deletedBy': deletedBy,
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

  static double _doubleFrom(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static List<String> _stringListFrom(dynamic value) {
    if (value is Iterable) {
      return value.map((item) => item.toString()).toList();
    }
    return const [];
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
