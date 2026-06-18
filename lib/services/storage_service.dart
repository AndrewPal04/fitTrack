import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Reference _profileRef(String uid) =>
      _storage.ref('profile_photos/$uid/avatar.jpg');

  Future<String> uploadProfilePhoto(String uid, File file) async {
    final ref = _profileRef(uid);
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  Future<String?> getProfilePhotoUrl(String uid) async {
    try {
      return await _profileRef(uid).getDownloadURL();
    } on FirebaseException {
      return null;
    }
  }
}
