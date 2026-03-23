import 'dart:io';
import '../../../core/exceptions/ocr_exception.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/services/ocr_service.dart';
import '../../../data/services/supabase_service.dart';
import '../../entities/subscription_entity.dart';

class PerformOcrUseCase {
  final OcrService _ocrService;
  final SubscriptionRepository _subscriptionRepository;

  PerformOcrUseCase(this._ocrService, this._subscriptionRepository);

  Future<String> call(File imageFile) async {
    // Check scan quota before making the API call
    final userId = SupabaseService.currentUser?.id;
    if (userId != null) {
      final subscription = await _subscriptionRepository.getSubscription(userId);
      final monthKey = DateFormatter.monthKey(DateTime.now());
      final usage = await _subscriptionRepository.getMonthlyUsage(userId, monthKey);

      if (usage >= subscription.monthlyScansAllowed) {
        throw OcrException(
          'You have reached your ${subscription.monthlyScansAllowed} scan limit for this month. '
          '${subscription.plan == SubscriptionPlan.free ? "Upgrade to Pro for more scans." : ""}',
          code: 'quota_exceeded',
        );
      }
    }

    final text = await _ocrService.extractText(imageFile);

    // Increment usage counter after successful OCR
    if (userId != null) {
      final monthKey = DateFormatter.monthKey(DateTime.now());
      await _subscriptionRepository.incrementUsage(userId, monthKey);
    }

    return text;
  }
}
