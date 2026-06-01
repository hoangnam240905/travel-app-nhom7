class DestinationModel {
  final String id;
  final String name;
  final String location;
  final String province;
  final String region; // 'Miền Bắc' | 'Miền Trung' | 'Miền Nam'
  final String category; // 'Biển đảo' | 'Di tích' | 'Núi rừng' | 'Ẩm thực'
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String description;
  final String distance; // e.g. '150km'
  final String transport; // e.g. 'Xe khách'
  final String duration; // e.g. '3h 30p'
  final String estimatedCost; // e.g. '500k - 1tr'
  final bool isFavorite;
  final List<String> galleryImages;
  final List<ReviewModel> reviews;

  const DestinationModel({
    required this.id,
    required this.name,
    required this.location,
    required this.province,
    required this.region,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.description,
    this.distance = '',
    this.transport = '',
    this.duration = '',
    this.estimatedCost = '',
    this.isFavorite = false,
    this.galleryImages = const [],
    this.reviews = const [],
  });

  DestinationModel copyWith({bool? isFavorite}) {
    return DestinationModel(
      id: id,
      name: name,
      location: location,
      province: province,
      region: region,
      category: category,
      imageUrl: imageUrl,
      rating: rating,
      reviewCount: reviewCount,
      description: description,
      distance: distance,
      transport: transport,
      duration: duration,
      estimatedCost: estimatedCost,
      isFavorite: isFavorite ?? this.isFavorite,
      galleryImages: galleryImages,
      reviews: reviews,
    );
  }
}

class ReviewModel {
  final String id;
  final String userName;
  final String avatarUrl;
  final double rating;
  final String comment;
  final String timeAgo;

  const ReviewModel({
    required this.id,
    required this.userName,
    required this.avatarUrl,
    required this.rating,
    required this.comment,
    required this.timeAgo,
  });
}
