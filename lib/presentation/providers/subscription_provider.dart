import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/services/stripe_service.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/usecases/subscription/get_subscription_usecase.dart';
import '../../domain/usecases/subscription/start_checkout_usecase.dart';
import 'auth_provider.dart';
import 'scan_provider.dart';

final stripeServiceProvider = Provider((_) => StripeService());

final getSubscriptionUseCaseProvider = Provider((ref) {
  return GetSubscriptionUseCase(ref.read(subscriptionRepositoryProvider));
});

final startCheckoutUseCaseProvider = Provider((ref) {
  return StartCheckoutUseCase(ref.read(stripeServiceProvider));
});

class SubscriptionNotifier extends AsyncNotifier<SubscriptionEntity?> {
  @override
  Future<SubscriptionEntity?> build() async {
    final userId = ref.watch(currentUserProvider)?.id;
    if (userId == null) return null;
    return ref.read(getSubscriptionUseCaseProvider).call(userId);
  }

  Future<void> startCheckout(String priceId) async {
    await ref.read(startCheckoutUseCaseProvider).call(priceId);
  }

  Future<void> openCustomerPortal() async {
    await ref.read(stripeServiceProvider).openCustomerPortal();
  }

  Future<void> refresh() async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(getSubscriptionUseCaseProvider).call(userId),
    );
  }
}

final subscriptionProvider =
    AsyncNotifierProvider<SubscriptionNotifier, SubscriptionEntity?>(
  SubscriptionNotifier.new,
);
