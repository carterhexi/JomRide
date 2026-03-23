import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instanceFor(
    bucket: 'gs://jomride-6bd5b.firebasestorage.app',
  );

  static Future<String> uploadDriverDocument({
    required String uid,
    required Uint8List bytes,
    required String fileName,
    required String docType,
  }) async {
    final ext = _safeExtension(fileName);

    final ref = _storage
        .ref()
        .child('drivers')
        .child(uid)
        .child('documents')
        .child('$docType.$ext');

    final metadata = SettableMetadata(
      contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
    );

    await ref.putData(bytes, metadata);
    return await ref.getDownloadURL();
  }

  static Future<String> uploadDriverProfileImage({
    required String uid,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final ext = _safeExtension(fileName);

    final ref = _storage
        .ref()
        .child('drivers')
        .child(uid)
        .child('profile')
        .child('avatar.$ext');

    final metadata = SettableMetadata(
      contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
    );

    await ref.putData(bytes, metadata);
    return await ref.getDownloadURL();
  }

  static Future<void> deleteDriverDocument({
    required String uid,
    required String fileName,
    required String docType,
  }) async {
    final ext = _safeExtension(fileName);

    final ref = _storage
        .ref()
        .child('drivers')
        .child(uid)
        .child('documents')
        .child('$docType.$ext');

    await ref.delete();
  }

  static String _safeExtension(String fileName) {
    final parts = fileName.split('.');
    if (parts.length < 2) return 'jpg';

    final ext = parts.last.toLowerCase();
    if (ext == 'jpg' || ext == 'jpeg' || ext == 'png') {
      return ext;
    }
    return 'jpg';
  }
}