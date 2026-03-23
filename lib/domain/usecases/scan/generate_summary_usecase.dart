import '../../../data/services/ai_service.dart';

class GenerateSummaryUseCase {
  final AiService _aiService;

  GenerateSummaryUseCase(this._aiService);

  Future<AiSummaryResult> call(String rawText) =>
      _aiService.generateSummary(rawText);
}
