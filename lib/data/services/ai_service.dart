import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/exceptions/network_exception.dart';
import 'dio_client.dart';

class AiSummaryResult {
  final String summary;
  final List<String> tasks;

  const AiSummaryResult({required this.summary, required this.tasks});
}

class AiService {
  final Dio _dio;

  AiService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  /// Sends raw OCR text to the AI edge function.
  /// Returns a structured summary and list of extracted tasks.
  Future<AiSummaryResult> generateSummary(String rawText) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.aiSummaryEndpoint,
        data: {'text': rawText},
      );

      final data = response.data;
      final summary = data?['summary'] as String? ?? '';
      final rawTasks = data?['tasks'] as List<dynamic>? ?? [];
      final tasks = rawTasks.map((t) => t.toString()).toList();

      return AiSummaryResult(summary: summary, tasks: tasks);
    } on DioException catch (e) {
      final error = e.error;
      if (error is NetworkException) throw error;
      throw NetworkException(e.message ?? 'AI summary request failed.');
    }
  }
}
