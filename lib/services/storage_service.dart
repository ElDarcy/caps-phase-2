import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload GCash QR payment proof
  Future<String> uploadGcashQrProof({
    required File file,
    required String paymentId,
  }) async {
    final ref = _storage.ref().child('payments/gcash/$paymentId.jpg');
    final uploadTask = await ref.putFile(file);
    return await uploadTask.ref.getDownloadURL();
  }

  /// Upload profile image
  Future<String> uploadProfileImage({
    required File file,
    required String userId,
  }) async {
    final ref = _storage.ref().child('users/$userId/profile.jpg');
    final uploadTask = await ref.putFile(file);
    return await uploadTask.ref.getDownloadURL();
  }

  /// Delete file by URL
  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // File may not exist
    }
  }
}
