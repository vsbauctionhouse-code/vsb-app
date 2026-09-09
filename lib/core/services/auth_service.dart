import 'storage_service.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final StorageService _storage = StorageService.instance;

  bool get isGuestUser {
    return _storage.getBool(StorageKeys.isGuestUser) ?? false;
  }

  bool get isLoggedIn {
    return !isGuestUser;
  }

  void setGuestUser(bool value) {
    _storage.setBool(StorageKeys.isGuestUser, value);
  }

  void logout() {
    _storage.setBool(StorageKeys.isGuestUser, true);
  }

  void login() {
    _storage.setBool(StorageKeys.isGuestUser, false);
  }
}
