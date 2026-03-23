import '../../../data/models/subscription_model.dart';
import '../../../data/repositories/subscription_repository.dart';

class GetSubscriptionUseCase {
  final SubscriptionRepository _repository;

  GetSubscriptionUseCase(this._repository);

  Future<SubscriptionModel> call(String userId) =>
      _repository.getSubscription(userId);
}
