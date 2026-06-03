import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/destination_model.dart';

class FavoriteService {
  FavoriteService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _favorites =>
      _firestore.collection('favorites');

  String favoriteId(String userId, String destinationId) =>
      '${userId}_$destinationId';

  Future<void> addFavorite(String userId, String destinationId) async {
    final id = favoriteId(userId, destinationId);
    await _favorites.doc(id).set({
      'favoriteId': id,
      'userId': userId,
      'destinationId': destinationId,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> removeFavorite(String userId, String destinationId) {
    return _favorites.doc(favoriteId(userId, destinationId)).delete();
  }

  Future<bool> isFavorite(String userId, String destinationId) async {
    final doc = await _favorites.doc(favoriteId(userId, destinationId)).get();
    return doc.exists;
  }

  Stream<List<String>> getFavoriteDestinationIds(String userId) {
    return _favorites.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map((doc) => doc.data()['destinationId']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
    });
  }

  Stream<List<DestinationModel>> getMyFavoriteDestinations(String userId) {
    return getFavoriteDestinationIds(userId).asyncMap((ids) async {
      if (ids.isEmpty) return const <DestinationModel>[];

      final destinations = <DestinationModel>[];
      for (final id in ids) {
        final doc = await _firestore.collection('destinations').doc(id).get();
        if (!doc.exists) continue;
        final destination = DestinationModel.fromFirestore(doc);
        if (destination.status == 'published') {
          destinations.add(destination.copyWith(isFavorite: true));
        }
      }
      return destinations;
    });
  }

  Future<void> toggleFavorite(String userId, String destinationId) async {
    if (await isFavorite(userId, destinationId)) {
      await removeFavorite(userId, destinationId);
    } else {
      await addFavorite(userId, destinationId);
    }
  }
}
