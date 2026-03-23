import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/exceptions/network_exception.dart';
import '../../core/exceptions/ocr_exception.dart';
import '../../core/utils/image_utils.dart';
import 'dio_client.dart';

class OcrService {
  final Dio _dio;

  OcrService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  /// Sends image to the OCR edge function and returns extracted text.
  Future<String> extractText(File imageFile) async {
    final base64Image = await ImageUtils.toBase64(imageFile);

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.ocrScanEndpoint,
        data: {'image': base64Image},
      );

      final text = response.data?['text'] as String?;

      if (text == null || text.trim().isEmpty) {
        throw OcrException.noTextFound();
      }

      return text.trim();
    } on DioException catch (e) {
      final error = e.error;
      if (error is NetworkException) throw error;
      throw NetworkException(e.message ?? 'OCR request failed.');
    }
  }
}
