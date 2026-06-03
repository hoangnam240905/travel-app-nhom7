import 'package:cloud_firestore/cloud_firestore.dart';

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
  final double latitude;
  final double longitude;
  final String status; // 'published', 'hidden', 'deleted'
  final List<String> tags;
  final List<ReviewModel> reviews;
  final double? distanceKm;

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
    this.latitude = 0,
    this.longitude = 0,
    this.status = 'published',
    this.tags = const [],
    this.reviews = const [],
    this.distanceKm,
  });

  factory DestinationModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};

    return DestinationModel(
      id: doc.id,
      name: _stringFrom(data['name']),
      location: _stringFrom(data['location']),
      province: _stringFrom(data['province']),
      region: _stringFrom(data['region']),
      category: _stringFrom(data['category']),
      imageUrl: _stringFrom(data['imageUrl']),
      rating: _doubleFrom(data['rating']),
      reviewCount: _intFrom(data['reviewCount']),
      description: _stringFrom(data['description']),
      distance: _stringFrom(data['distance']),
      transport: _stringFrom(data['transport']),
      duration: _stringFrom(data['duration']),
      estimatedCost: _stringFrom(data['estimatedCost']),
      isFavorite: data['isFavorite'] == true,
      galleryImages: _stringListFrom(data['galleryImages']),
      latitude: _doubleFrom(data['latitude']),
      longitude: _doubleFrom(data['longitude']),
      status: _stringFrom(data['status'], fallback: 'published'),
      tags: _stringListFrom(data['tags']),
      distanceKm: data['distanceKm'] == null
          ? null
          : _doubleFrom(data['distanceKm']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'location': location,
      'province': province,
      'region': region,
      'category': category,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'description': description,
      'distance': distance,
      'transport': transport,
      'duration': duration,
      'estimatedCost': estimatedCost,
      'isFavorite': isFavorite,
      'galleryImages': galleryImages,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'tags': tags,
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

  DestinationModel copyWith({
    bool? isFavorite,
    String? status,
    double? distanceKm,
    bool clearDistanceKm = false,
  }) {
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
      latitude: latitude,
      longitude: longitude,
      status: status ?? this.status,
      tags: tags,
      reviews: reviews,
      distanceKm: clearDistanceKm ? null : distanceKm ?? this.distanceKm,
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
