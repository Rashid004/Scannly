import 'dart:io';
import 'dart:convert';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../constants/app_constants.dart';

class ImageUtils {
  ImageUtils._();

  /// Compress an image file and return the compressed bytes
  static Future<Uint8List> compress(File file) async {
    final result = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: AppConstants.imageMaxWidth,
      minHeight: AppConstants.imageMaxHeight,
      quality: AppConstants.imageQuality,
      format: CompressFormat.jpeg,
    );

    if (result == null) {
      // Fallback: return original bytes if compression fails
      return await file.readAsBytes();
    }
    return result;
  }

  /// Compress and convert to base64 string for API transmission
  static Future<String> toBase64(File file) async {
    final bytes = await compress(file);
    return base64Encode(bytes);
  }

  /// Check if file size is within limits
  static Future<bool> isWithinSizeLimit(File file) async {
    final bytes = await file.length();
    return bytes <= AppConstants.maxImageSizeKb * 1024;
  }

  /// Get file extension
  static String extension(File file) =>
      file.path.split('.').last.toLowerCase();

  /// Check if file is a supported image type
  static bool isSupportedFormat(File file) {
    final ext = extension(file);
    return ['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(ext);
  }
}
