class AppConstants {
  AppConstants._();

  static const String appName = 'Scannly';
  static const String appVersion = '1.0.0';

  // Free tier limits
  static const int freeMonthlyScans = 5;
  static const int proMonthlyScans = 100;

  // Image constraints
  static const int maxImageSizeKb = 4096; // 4MB after compression
  static const int imageMaxWidth = 1024;
  static const int imageMaxHeight = 1024;
  static const int imageQuality = 80;

  // Pagination
  static const int historyPageSize = 20;
  static const int tasksPageSize = 50;

  // Cache TTL
  static const Duration cacheDuration = Duration(minutes: 5);
}
