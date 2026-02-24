import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ─── Upload Resource File ───
  Future<String?> uploadResourceFile(File file, String resourceId) async {
    try {
      final ref = _storage.ref().child('resources/$resourceId/${file.uri.pathSegments.last}');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // ─── Upload Thumbnail ───
  Future<String?> uploadThumbnail(File file, String resourceId) async {
    try {
      final ref = _storage.ref().child('thumbnails/$resourceId/${file.uri.pathSegments.last}');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // ─── Upload Profile Image ───
  Future<String?> uploadProfileImage(File file, String userId) async {
    try {
      final ref = _storage.ref().child('profiles/$userId/avatar.jpg');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // ─── Delete File ───
  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (e) {
      // File may not exist
    }
  }
}
