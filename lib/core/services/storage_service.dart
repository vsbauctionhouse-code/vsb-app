import 'package:shared_preferences/shared_preferences.dart';

class StorageKeys {
  static const String token = 'token';
  static const String isSignedUp = 'is_signed_up';
  static const String isOtpVerified = 'is_otp_verified';
  static const String isGuestUser = 'is_guest_user';
  static const String userEmail = 'user_email';
  static const String deliveryOption = 'delivery_option';
  static const String fcmToken = 'fcm_token';
}
class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  void setString(String key, String value) {
    _prefs.setString(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  void setBool(String key, bool value) {
    _prefs.setBool(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  void setInt(String key, int value) {
    _prefs.setInt(key, value);
  }

  void remove(String key) {
    _prefs.remove(key);
  }

  void clear() {
    _prefs.clear();
  }
}
