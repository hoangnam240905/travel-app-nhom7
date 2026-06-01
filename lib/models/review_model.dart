class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String avatarUrl;
  final double rating;
  final String comment;
  final String timeAgo;
  final String? destinationId;
  final String? destinationName;
  final String? reply;

  const ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.avatarUrl,
    required this.rating,
    required this.comment,
    required this.timeAgo,
    this.destinationId,
    this.destinationName,
    this.reply,
  });
}
