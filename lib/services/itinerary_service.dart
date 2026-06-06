import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/destination_model.dart';
import '../models/itinerary_item_model.dart';
import '../models/itinerary_model.dart';

class ItineraryService {
  ItineraryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _itineraries =>
      _firestore.collection('itineraries');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<String> createItinerary({
    required String userId,
    required String title,
    String destination = '',
    String startDate = '',
    String endDate = '',
    String duration = '',
    String summary = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw Exception('Vui lòng nhập tên lịch trình');
    }

    final doc = _itineraries.doc();
    final model = ItineraryModel(
      id: doc.id,
      userId: userId,
      title: trimmedTitle,
      destination: destination.trim(),
      startDate: startDate.trim(),
      endDate: endDate.trim(),
      date: startDate.trim(),
      duration: duration.trim(),
      summary: summary.trim(),
    );
    final data = model.toFirestore();
    data['itineraryId'] = doc.id;
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await doc.set(data);
    await _adjustUserCounter(userId, 'checkInCount', 1);
    return doc.id;
  }

  Future<void> updateItinerary(String itineraryId, Map<String, dynamic> data) {
    return _itineraries.doc(itineraryId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteItinerary(String itineraryId) async {
    final doc = await _itineraries.doc(itineraryId).get();
    final userId = doc.data()?['userId']?.toString() ?? '';
    await _itineraries.doc(itineraryId).delete();
    if (doc.exists && userId.isNotEmpty) {
      await _adjustUserCounter(userId, 'checkInCount', -1);
    }
  }

  Stream<List<ItineraryModel>> getMyItineraries(String userId) {
    return _itineraries.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final itineraries = snapshot.docs
          .map(ItineraryModel.fromFirestore)
          .toList();
      itineraries.sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
      return itineraries;
    });
  }

  Stream<int> watchItineraryCount(String userId) {
    if (userId.trim().isEmpty) return Stream.value(0);
    return getMyItineraries(userId).map((itineraries) => itineraries.length);
  }

  Stream<List<ItineraryItemModel>> getItineraryItems(String itineraryId) {
    return _itineraries.doc(itineraryId).collection('items').snapshots().map((
      snapshot,
    ) {
      final items = snapshot.docs
          .map(ItineraryItemModel.fromFirestore)
          .toList();
      items.sort((a, b) {
        final dayCompare = a.dayIndex.compareTo(b.dayIndex);
        if (dayCompare != 0) return dayCompare;
        return a.order.compareTo(b.order);
      });
      return items;
    });
  }

  Future<void> addDestinationToItinerary({
    required String itineraryId,
    required DestinationModel destination,
    int dayIndex = 1,
    String visitDate = '',
    String note = '',
  }) async {
    final itineraryRef = _itineraries.doc(itineraryId);
    final itemRef = itineraryRef.collection('items').doc(destination.id);

    await _firestore.runTransaction((transaction) async {
      final itemDoc = await transaction.get(itemRef);
      if (itemDoc.exists) {
        throw Exception('Địa danh đã có trong lịch trình');
      }

      final itineraryDoc = await transaction.get(itineraryRef);
      final data = itineraryDoc.data();
      final ids = data == null
          ? <String>[]
          : (data['destinationIds'] as List<dynamic>? ?? const [])
                .map((item) => item.toString())
                .toList();
      if (ids.contains(destination.id)) {
        throw Exception('Địa danh đã có trong lịch trình');
      }

      final order = ids.length;
      final item = ItineraryItemModel(
        id: destination.id,
        destinationId: destination.id,
        destinationName: destination.name,
        imageUrl: destination.imageUrl,
        province: destination.province,
        category: destination.category,
        dayIndex: dayIndex,
        visitDate: visitDate,
        order: order,
        note: note.trim(),
      ).toFirestore();
      item['itemId'] = destination.id;
      item['createdAt'] = FieldValue.serverTimestamp();

      transaction.set(itemRef, item);
      transaction.update(itineraryRef, {
        'destinationIds': FieldValue.arrayUnion([destination.id]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> removeDestinationFromItinerary(
    String itineraryId,
    String destinationId,
  ) async {
    final itineraryRef = _itineraries.doc(itineraryId);
    await _firestore.runTransaction((transaction) async {
      transaction.delete(itineraryRef.collection('items').doc(destinationId));
      transaction.update(itineraryRef, {
        'destinationIds': FieldValue.arrayRemove([destinationId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> updateItemOrder({
    required String itineraryId,
    required String itemId,
    required int order,
  }) {
    return _itineraries.doc(itineraryId).collection('items').doc(itemId).update(
      {'order': order},
    );
  }

  Future<void> _adjustUserCounter(
    String userId,
    String field,
    int delta,
  ) async {
    if (userId.trim().isEmpty) return;
    final userRef = _users.doc(userId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      final data = snapshot.data();
      final current = data == null || data[field] is! num
          ? 0
          : (data[field] as num).toInt();
      final next = current + delta < 0 ? 0 : current + delta;
      transaction.set(userRef, {
        field: next,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }
}
