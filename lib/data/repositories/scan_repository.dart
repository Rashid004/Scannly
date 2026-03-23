import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/storage_constants.dart';
import '../../core/exceptions/network_exception.dart';
import '../../core/utils/image_utils.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/scan_entity.dart';
import '../models/scan_model.dart';
import '../services/supabase_service.dart';

class ScanRepository {
  final _client = SupabaseService.client;
  final _storage = SupabaseService.storage;
  final _uuid = const Uuid();

  /// Upload image to Supabase Storage and return the public URL
  Future<String> uploadImage(File file, String userId) async {
    try {
      final bytes = await ImageUtils.compress(file);
      final fileName = '${_uuid.v4()}.jpg';
      final path = '$userId/$fileName';

      await _storage.from(StorageConstants.scansBucket).uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
          );

      return _storage.from(StorageConstants.scansBucket).getPublicUrl(path);
    } catch (e) {
      appLogger.e('Image upload failed', error: e);
      throw NetworkException('Failed to upload image. Please try again.');
    }
  }

  /// Save a completed scan to the database
  Future<ScanModel> saveScan(ScanEntity scan) async {
    try {
      final data = await _client
          .from('scans')
          .insert(ScanModel.fromEntity(scan).toJson())
          .select()
          .single();

      return ScanModel.fromJson(data);
    } catch (e) {
      appLogger.e('Save scan failed', error: e);
      throw NetworkException('Failed to save scan. Please try again.');
    }
  }

  /// Get paginated scan history for the current user
  Future<List<ScanModel>> getScans({int page = 0}) async {
    try {
      final from = page * AppConstants.historyPageSize;
      final to = from + AppConstants.historyPageSize - 1;

      final data = await _client
          .from('scans')
          .select()
          .order('created_at', ascending: false)
          .range(from, to);

      return (data as List<dynamic>)
          .map((row) => ScanModel.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      appLogger.e('Get scans failed', error: e);
      throw NetworkException('Failed to load scan history.');
    }
  }

  /// Get a single scan by ID
  Future<ScanModel> getScanById(String id) async {
    try {
      final data = await _client
          .from('scans')
          .select('*, tasks(*)')
          .eq('id', id)
          .single();

      return ScanModel.fromJson(data);
    } catch (e) {
      appLogger.e('Get scan by id failed', error: e);
      throw NetworkException('Failed to load scan details.');
    }
  }

  /// Delete a scan and its associated image
  Future<void> deleteScan(String scanId, {String? imageUrl}) async {
    try {
      await _client.from('scans').delete().eq('id', scanId);

      // Also remove from storage if URL is known
      if (imageUrl != null) {
        final uri = Uri.parse(imageUrl);
        final pathParts = uri.pathSegments;
        final bucketIndex = pathParts.indexOf(StorageConstants.scansBucket);
        if (bucketIndex != -1 && bucketIndex + 1 < pathParts.length) {
          final storagePath = pathParts.sublist(bucketIndex + 1).join('/');
          await _storage.from(StorageConstants.scansBucket).remove([storagePath]);
        }
      }
    } catch (e) {
      appLogger.e('Delete scan failed', error: e);
      throw NetworkException('Failed to delete scan.');
    }
  }
}
