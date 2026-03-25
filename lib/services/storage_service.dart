import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Firebase Storage service for file uploads (RDB certificates, profile images, etc.)
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload RDB certificate for a mechanic
  /// 
  /// Returns the URL of the uploaded file
  Future<String> uploadRDBCertificate({
    required String mechanicId,
    required File certificateFile,
    required String fileName,
  }) async {
    try {
      debugPrint('📤 Uploading RDB certificate for mechanic: $mechanicId');

      final storageRef = _storage.ref();
      final certificateRef = storageRef
          .child('rdb_certificates')
          .child(mechanicId)
          .child(fileName);

      // Upload file
      final uploadTask = await certificateRef.putFile(
        certificateFile,
        SettableMetadata(
          contentType: 'application/pdf',
          customMetadata: {
            'mechanicId': mechanicId,
            'uploadedAt': DateTime.now().toIso8601String(),
          },
        ),
      );

      // Get download URL
      final downloadUrl = await certificateRef.getDownloadURL();
      debugPrint('✅ Certificate uploaded: $downloadUrl');

      return downloadUrl;
    } on FirebaseException catch (e) {
      debugPrint('Firebase storage error: ${e.code} - ${e.message}');
      throw Exception('Failed to upload certificate: ${e.message}');
    } catch (e) {
      debugPrint('Storage upload error: $e');
      rethrow;
    }
  }

  /// Upload profile image for a user
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      debugPrint('📤 Uploading profile image for user: $userId');

      final storageRef = _storage.ref();
      final imageRef = storageRef
          .child('profile_images')
          .child(userId)
          .child('profile.jpg');

      await imageRef.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final downloadUrl = await imageRef.getDownloadURL();
      debugPrint('✅ Profile image uploaded: $downloadUrl');

      return downloadUrl;
    } catch (e) {
      debugPrint('Profile upload error: $e');
      rethrow;
    }
  }

  /// Delete RDB certificate from storage
  Future<void> deleteRDBCertificate({
    required String mechanicId,
    required String fileName,
  }) async {
    try {
      final storageRef = _storage.ref();
      await storageRef
          .child('rdb_certificates')
          .child(mechanicId)
          .child(fileName)
          .delete();

      debugPrint('✅ Certificate deleted: $fileName');
    } catch (e) {
      debugPrint('Delete certificate error: $e');
      rethrow;
    }
  }

  /// Get download URL for a file
  Future<String> getDownloadURL({
    required String path,
  }) async {
    try {
      return await _storage.ref(path).getDownloadURL();
    } catch (e) {
      debugPrint('Get URL error: $e');
      rethrow;
    }
  }
}
