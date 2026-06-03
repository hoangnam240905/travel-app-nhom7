import 'package:cloud_firestore/cloud_firestore.dart';

class ItineraryItemModel {
  final String id;
  final String itemId;
  final String destinationId;
  final String destinationName;
  final String imageUrl;
  final String province;
  final String category;
  final int dayIndex;
  final String visitDate;
  final int order;
  final String note;
  final DateTime? createdAt;

  const ItineraryItemModel({
    required this.id,
    String? itemId,
    required this.destinationId,
    required this.destinationName,
    this.imageUrl = '',
    this.province = '',
    this.category = '',
    this.dayIndex = 1,
    this.visitDate = '',
    this.order = 0,
    this.note = '',
    this.createdAt,
  }) : itemId = itemId ?? id;

  factory ItineraryItemModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};

    return ItineraryItemModel(
      id: doc.id,
      itemId: _stringFrom(data['itemId'], fallback: doc.id),
      destinationId: _stringFrom(data['destinationId']),
      destinationName: _stringFrom(data['destinationName']),
      imageUrl: _stringFrom(data['imageUrl']),
      province: _stringFrom(data['province']),
      category: _stringFrom(data['category']),
      dayIndex: _intFrom(data['dayIndex'], fallback: 1),
      visitDate: _stringFrom(data['visitDate']),
      order: _intFrom(data['order']),
      note: _stringFrom(data['note']),
      createdAt: _dateTimeFrom(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'itemId': itemId,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'imageUrl': imageUrl,
      'province': province,
      'category': category,
      'dayIndex': dayIndex,
      'visitDate': visitDate,
      'order': order,
      'note': note,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  static String _stringFrom(dynamic value, {String fallback = ''}) {
    return value == null ? fallback : value.toString();
  }

  static int _intFrom(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static DateTime? _dateTimeFrom(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
