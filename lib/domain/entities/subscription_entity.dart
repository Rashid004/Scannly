import 'package:equatable/equatable.dart';

enum SubscriptionPlan { free, pro, enterprise }

enum SubscriptionStatus { active, canceled, pastDue, trialing }

class SubscriptionEntity extends Equatable {
  final String userId;
  final SubscriptionPlan plan;
  final SubscriptionStatus status;
  final String? stripeCustomerId;
  final String? stripeSubscriptionId;
  final DateTime? currentPeriodEnd;

  const SubscriptionEntity({
    required this.userId,
    required this.plan,
    required this.status,
    this.stripeCustomerId,
    this.stripeSubscriptionId,
    this.currentPeriodEnd,
  });

  bool get isActive =>
      status == SubscriptionStatus.active || status == SubscriptionStatus.trialing;

  bool get isPro => plan == SubscriptionPlan.pro && isActive;

  bool get isEnterprise => plan == SubscriptionPlan.enterprise && isActive;

  bool get canScan => isActive;

  int get monthlyScansAllowed {
    switch (plan) {
      case SubscriptionPlan.free:
        return 5;
      case SubscriptionPlan.pro:
        return 100;
      case SubscriptionPlan.enterprise:
        return 1000;
    }
  }

  @override
  List<Object?> get props => [
        userId,
        plan,
        status,
        stripeCustomerId,
        stripeSubscriptionId,
        currentPeriodEnd,
      ];
}
