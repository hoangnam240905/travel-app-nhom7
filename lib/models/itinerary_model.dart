import 'package:cloud_firestore/cloud_firestore.dart';

class ItineraryModel {
  final String id;
  final String itineraryId;
  final String userId;
  final String title;
  final String destination;
  final String startDate;
  final String endDate;
  final String date;
  final String duration;
  final String summary;
  final List<String> highlights;
  final List<String> destinationIds;
  final bool isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ItineraryModel({
    required this.id,
    String? itineraryId,
    required this.userId,
    required this.title,
    this.destination = '',
    this.startDate = '',
    this.endDate = '',
    this.date = '',
    this.duration = '',
    this.summary = '',
    this.highlights = const [],
    this.destinationIds = const [],
    this.isFavorite = false,
    this.createdAt,
    this.updatedAt,
  }) : itineraryId = itineraryId ?? id;

  factory ItineraryModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};

    return ItineraryModel(
      id: doc.id,
      itineraryId: _stringFrom(data['itineraryId'], fallback: doc.id),
      userId: _stringFrom(data['userId']),
      title: _stringFrom(data['title']),
      destination: _stringFrom(data['destination']),
      startDate: _stringFrom(data['startDate']),
      endDate: _stringFrom(data['endDate']),
      date: _stringFrom(data['date']),
      duration: _stringFrom(data['duration']),
      summary: _stringFrom(data['summary']),
      highlights: _stringListFrom(data['highlights']),
      destinationIds: _stringListFrom(data['destinationIds']),
      isFavorite: data['isFavorite'] == true,
      createdAt: _dateTimeFrom(data['createdAt']),
      updatedAt: _dateTimeFrom(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'itineraryId': itineraryId,
      'userId': userId,
      'title': title,
      'destination': destination,
      'startDate': startDate,
      'endDate': endDate,
      'date': date,
      'duration': duration,
      'summary': summary,
      'highlights': highlights,
      'destinationIds': destinationIds,
      'isFavorite': isFavorite,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': updatedAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
    };
  }

  static String _stringFrom(dynamic value, {String fallback = ''}) {
    return value == null ? fallback : value.toString();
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
}
