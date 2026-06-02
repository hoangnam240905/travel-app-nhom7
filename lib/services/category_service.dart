import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryService {
  CategoryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  static const List<String> fallbackCategoryNames = [
    'Biển đảo',
    'Di tích',
    'Núi rừng',
    'Ẩm thực',
    'Văn hóa',
    'Khu vui chơi',
  ];

  Stream<List<String>> getActiveCategoryNames() {
    return _firestore
        .collection('categories')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => _withFallback(_namesFromDocs(snapshot.docs)))
        .handleError((_) => fallbackCategoryNames);
  }

  Future<List<String>> getActiveCategoryNamesOnce() async {
    try {
      final snapshot = await _firestore
          .collection('categories')
          .where('isActive', isEqualTo: true)
          .get();
      return _withFallback(_namesFromDocs(snapshot.docs));
    } catch (_) {
      return fallbackCategoryNames;
    }
  }

  List<String> _namesFromDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final names = docs
        .map((doc) {
          final name = doc.data()['name'];
          return name == null ? '' : name.toString().trim();
        })
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    names.sort();
    return names;
  }

  List<String> _withFallback(List<String> names) {
    return names.isEmpty ? fallbackCategoryNames : names;
  }
}
