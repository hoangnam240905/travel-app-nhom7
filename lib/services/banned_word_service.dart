import 'package:cloud_firestore/cloud_firestore.dart';

class BannedWordService {
  BannedWordService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<String>> getActiveBannedWords() async {
    final snapshot = await _firestore
        .collection('banned_words')
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => doc.data()['word'])
        .where((word) => word != null)
        .map((word) => word.toString().trim().toLowerCase())
        .where((word) => word.isNotEmpty)
        .toList();
  }

  Future<bool> containsBannedWord(String content) async {
    final normalized = content.toLowerCase();
    final words = await getActiveBannedWords();
    return words.any(normalized.contains);
  }
}
