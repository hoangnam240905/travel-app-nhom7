import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadDestinationImage(
    File imageFile,
    String destinationId,
  ) async {
    final ref = _storage.ref('destinations/$destinationId/main.jpg');
    final task = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return task.ref.getDownloadURL();
  }

  Future<List<String>> uploadDestinationGalleryImages(
    List<File> files,
    String destinationId,
  ) async {
    final urls = <String>[];
    for (final file in files) {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref(
        'destinations/$destinationId/gallery/$timestamp.jpg',
      );
      final task = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      urls.add(await task.ref.getDownloadURL());
    }
    return urls;
  }
}
