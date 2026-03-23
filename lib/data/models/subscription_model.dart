import '../../domain/entities/subscription_entity.dart';

class SubscriptionModel extends SubscriptionEntity {
  const SubscriptionModel({
    required super.userId,
    required super.plan,
    required super.status,
    super.stripeCustomerId,
    super.stripeSubscriptionId,
    super.currentPeriodEnd,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      SubscriptionModel(
        userId: json['user_id'] as String,
        plan: _parsePlan(json['plan'] as String? ?? 'free'),
        status: _parseStatus(json['status'] as String? ?? 'active'),
        stripeCustomerId: json['stripe_customer_id'] as String?,
        stripeSubscriptionId: json['stripe_subscription_id'] as String?,
        currentPeriodEnd: json['current_period_end'] != null
            ? DateTime.parse(json['current_period_end'] as String)
            : null,
      );

  /// Free tier default when no subscription record exists
  factory SubscriptionModel.free(String userId) => SubscriptionModel(
        userId: userId,
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'plan': plan.name,
        'status': status.name,
        'stripe_customer_id': stripeCustomerId,
        'stripe_subscription_id': stripeSubscriptionId,
        'current_period_end': currentPeriodEnd?.toIso8601String(),
      };

  static SubscriptionPlan _parsePlan(String value) {
    return SubscriptionPlan.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SubscriptionPlan.free,
    );
  }

  static SubscriptionStatus _parseStatus(String value) {
    return SubscriptionStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SubscriptionStatus.active,
    );
  }
}
