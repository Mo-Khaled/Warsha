import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:warsha_app/core/constants/app_constants.dart';

class SecureStorage {
  final FlutterSecureStorage _storage;

  // Broadcast stream that fires when all credentials are cleared due to auth
  // expiry, so the AuthBloc can react without the interceptor knowing about it.
  static final _authExpiredController = StreamController<void>.broadcast();
  static Stream<void> get authExpiredStream => _authExpiredController.stream;

  SecureStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: AppConstants.accessTokenKey, value: token);

  Future<String?> getAccessToken() =>
      _storage.read(key: AppConstants.accessTokenKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: AppConstants.refreshTokenKey, value: token);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.refreshTokenKey);

  Future<void> saveUserRole(String role) =>
      _storage.write(key: AppConstants.userRoleKey, value: role);

  Future<String?> getUserRole() => _storage.read(key: AppConstants.userRoleKey);

  Future<void> savePendingVerificationEmail(String email) => _storage.write(
    key: AppConstants.pendingVerificationEmailKey,
    value: email,
  );

  Future<String?> getPendingVerificationEmail() =>
      _storage.read(key: AppConstants.pendingVerificationEmailKey);

  Future<void> clearPendingVerificationEmail() =>
      _storage.delete(key: AppConstants.pendingVerificationEmailKey);

  Future<void> saveUserInfo(String json) =>
      _storage.write(key: AppConstants.userInfoKey, value: json);

  Future<String?> getUserInfo() =>
      _storage.read(key: AppConstants.userInfoKey);

  Future<void> clearAll() => _storage.deleteAll();

  // Clears all credentials AND notifies listeners that the session has expired.
  // Use this instead of clearAll() when expiry is caused by auth failure rather
  // than a deliberate user logout.
  Future<void> clearAllAndNotify() async {
    await _storage.deleteAll();
    _authExpiredController.add(null);
  }
}
