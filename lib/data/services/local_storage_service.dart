import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/storage_constants.dart';

class LocalStorageService {
  LocalStorageService._();

  static late SharedPreferences _prefs;
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ─── Theme ───────────────────────────────────────────────
  static String get theme => _prefs.getString(StorageConstants.themeKey) ?? 'system';

  static Future<void> setTheme(String value) =>
      _prefs.setString(StorageConstants.themeKey, value);

  // ─── Notifications ────────────────────────────────────────
  static bool get notificationsEnabled =>
      _prefs.getBool(StorageConstants.notificationsEnabledKey) ?? true;

  static Future<void> setNotificationsEnabled(bool value) =>
      _prefs.setBool(StorageConstants.notificationsEnabledKey, value);

  // ─── Onboarding ───────────────────────────────────────────
  static bool get onboardingCompleted =>
      _prefs.getBool(StorageConstants.onboardingCompletedKey) ?? false;

  static Future<void> setOnboardingCompleted() =>
      _prefs.setBool(StorageConstants.onboardingCompletedKey, true);

  // ─── Secure storage ───────────────────────────────────────
  static Future<String?> getStripeCustomerId() =>
      _secureStorage.read(key: StorageConstants.stripeCustomerIdKey);

  static Future<void> setStripeCustomerId(String id) =>
      _secureStorage.write(key: StorageConstants.stripeCustomerIdKey, value: id);

  static Future<void> clearSecureStorage() => _secureStorage.deleteAll();
}
