import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/api_constants.dart';
import '../../core/exceptions/network_exception.dart';
import 'dio_client.dart';

class StripeService {
  final Dio _dio;

  StripeService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  /// Creates a Stripe Checkout session and opens it in the browser.
  Future<void> startCheckout(String priceId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.stripeCheckoutEndpoint,
        data: {'price_id': priceId},
      );

      final checkoutUrl = response.data?['url'] as String?;
      if (checkoutUrl == null) throw const NetworkException('Could not create checkout session.');

      await _launch(checkoutUrl);
    } on DioException catch (e) {
      final error = e.error;
      if (error is NetworkException) throw error;
      throw NetworkException(e.message ?? 'Checkout failed.');
    }
  }

  /// Opens the Stripe Customer Portal for subscription management.
  Future<void> openCustomerPortal() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.stripePortalEndpoint,
      );

      final portalUrl = response.data?['url'] as String?;
      if (portalUrl == null) throw const NetworkException('Could not open billing portal.');

      await _launch(portalUrl);
    } on DioException catch (e) {
      final error = e.error;
      if (error is NetworkException) throw error;
      throw NetworkException(e.message ?? 'Portal request failed.');
    }
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw NetworkException('Could not open URL: $url');
    }
  }
}
