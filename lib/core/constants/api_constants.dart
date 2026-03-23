import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get stripePublishableKey =>
      dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';

  // Supabase Edge Function endpoints
  static String get ocrScanEndpoint => '/functions/v1/ocr-scan';
  static String get aiSummaryEndpoint => '/functions/v1/ai-summary';
  static String get stripeCheckoutEndpoint => '/functions/v1/stripe-checkout';
  static String get stripePortalEndpoint => '/functions/v1/stripe-portal';
}
