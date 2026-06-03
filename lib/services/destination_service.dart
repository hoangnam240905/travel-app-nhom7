import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/destination_model.dart';

class DestinationService {
  DestinationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('destinations');

  Stream<List<DestinationModel>> getPublishedDestinations() {
    return _collection
        .where('status', isEqualTo: 'published')
        .snapshots()
        .map(_mapDestinationSnapshot);
  }

  Future<List<DestinationModel>> getPublishedDestinationsOnce() async {
    final snapshot = await _collection
        .where('status', isEqualTo: 'published')
        .get();
    return _mapDestinationSnapshot(snapshot);
  }

  Stream<List<DestinationModel>> getManageableDestinations() {
    return _collection.snapshots().map((snapshot) {
      final destinations = _mapDestinationSnapshot(
        snapshot,
      ).where((destination) => destination.status != 'deleted').toList();
      destinations.sort((a, b) => a.name.compareTo(b.name));
      return destinations;
    });
  }

  Future<DestinationModel?> getDestinationById(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return DestinationModel.fromFirestore(doc);
  }

  Future<void> createDestination(DestinationModel destination) async {
    await createDestinationAndReturnId(destination);
  }

  Future<String> createDestinationAndReturnId(
    DestinationModel destination,
  ) async {
    final data = destination.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();

    if (destination.id.isEmpty) {
      final doc = await _collection.add(data);
      return doc.id;
    }

    await _collection.doc(destination.id).set(data);
    return destination.id;
  }

  Future<void> updateDestination(String id, Map<String, dynamic> data) {
    return _collection.doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> hideDestination(String id) {
    return updateDestination(id, {'status': 'hidden'});
  }

  Future<void> publishDestination(String id) {
    return updateDestination(id, {'status': 'published'});
  }

  Future<void> softDeleteDestination(String id) {
    return updateDestination(id, {'status': 'deleted'});
  }

  Stream<List<DestinationModel>> getDestinationsByCategory(String category) {
    return _collection
        .where('status', isEqualTo: 'published')
        .where('category', isEqualTo: category)
        .snapshots()
        .map(_mapDestinationSnapshot);
  }

  Stream<List<DestinationModel>> searchDestinations(String keyword) {
    final normalizedKeyword = keyword.trim().toLowerCase();
    return getPublishedDestinations().map((destinations) {
      if (normalizedKeyword.isEmpty) return destinations;
      return destinations.where((destination) {
        return destination.name.toLowerCase().contains(normalizedKeyword) ||
            destination.location.toLowerCase().contains(normalizedKeyword) ||
            destination.province.toLowerCase().contains(normalizedKeyword) ||
            destination.region.toLowerCase().contains(normalizedKeyword) ||
            destination.category.toLowerCase().contains(normalizedKeyword) ||
            destination.tags.any(
              (tag) => tag.toLowerCase().contains(normalizedKeyword),
            );
      }).toList();
    });
  }

  List<DestinationModel> _mapDestinationSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs.map(DestinationModel.fromFirestore).toList();
  }
}
