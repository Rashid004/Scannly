import '../../../data/services/stripe_service.dart';

class StartCheckoutUseCase {
  final StripeService _stripeService;

  StartCheckoutUseCase(this._stripeService);

  Future<void> call(String priceId) => _stripeService.startCheckout(priceId);
}
