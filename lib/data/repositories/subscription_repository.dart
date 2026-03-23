import '../../core/exceptions/network_exception.dart';
import '../../core/utils/logger.dart';
import '../models/subscription_model.dart';
import '../services/supabase_service.dart';

class SubscriptionRepository {
  final _client = SupabaseService.client;

  Future<SubscriptionModel> getSubscription(String userId) async {
    try {
      final data = await _client
          .from('subscriptions')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (data == null) return SubscriptionModel.free(userId);
      return SubscriptionModel.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      appLogger.e('Get subscription failed', error: e);
      // Graceful degradation — return free tier on error
      return SubscriptionModel.free(userId);
    }
  }

  Future<int> getMonthlyUsage(String userId, String monthKey) async {
    try {
      final data = await _client
          .from('scan_usage')
          .select('count')
          .eq('user_id', userId)
          .eq('month_year', monthKey)
          .maybeSingle();

      return (data?['count'] as int?) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<void> incrementUsage(String userId, String monthKey) async {
    try {
      await _client.rpc('increment_scan_usage', params: {
        'p_user_id': userId,
        'p_month_year': monthKey,
      });
    } catch (e) {
      appLogger.e('Increment usage failed', error: e);
      throw NetworkException('Failed to update scan usage.');
    }
  }
}
