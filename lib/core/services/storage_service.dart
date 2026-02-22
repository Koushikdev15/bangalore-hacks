import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final _supabase = Supabase.instance.client;
  final _uuid = const Uuid();
  final String _bucketName = 'healsense-media';

  /// Uploads a file to Supabase Storage and returns the public download URL.
  /// [path] should be the directory path, e.g., 'checkins/wound_images'
  Future<String?> uploadFile(File file, String path) async {
    try {
      final String fileName = '${_uuid.v4()}_${file.path.split('/').last}';
      final String fullPath = '$path/$fileName';

      // Upload file with a 15-second timeout to prevent indefinite hanging
      await _supabase.storage.from(_bucketName).upload(
            fullPath,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          ).timeout(const Duration(seconds: 15));

      // Get public URL
      final String publicUrl = _supabase.storage.from(_bucketName).getPublicUrl(fullPath);
      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading file to Supabase: $e');
      return null;
    }
  }

  /// Deletes a file from Supabase Storage given its public URL or path.
  Future<void> deleteFile(String pathOrUrl) async {
    try {
      // If it's a full URL, we need to extract the path inside the bucket
      String path = pathOrUrl;
      if (pathOrUrl.startsWith('http')) {
        // Example URL: https://.../storage/v1/object/public/healsense-media/checkins/...
        final parts = pathOrUrl.split('/$_bucketName/');
        if (parts.length > 1) {
          path = parts.last;
        }
      }
      
      await _supabase.storage.from(_bucketName).remove([path]);
    } catch (e) {
      debugPrint('Error deleting file from Supabase: $e');
    }
  }
}
