import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const _keyAccessToken  = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserId       = 'user_id';
  static const _keyThemeMode    = 'theme_mode';
  static const _keyOnboarded    = 'onboarded';

  final FlutterSecureStorage _secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ── Access Token ──────────────────────────────────────────────────────
  Future<void>    saveAccessToken(String token) =>
      _secure.write(key: _keyAccessToken, value: token);
  Future<String?> getAccessToken()  => _secure.read(key: _keyAccessToken);
  Future<void>    deleteAccessToken()=> _secure.delete(key: _keyAccessToken);

  // ── Refresh Token ─────────────────────────────────────────────────────
  Future<void>    saveRefreshToken(String token) =>
      _secure.write(key: _keyRefreshToken, value: token);
  Future<String?> getRefreshToken() => _secure.read(key: _keyRefreshToken);

  // ── User ID ───────────────────────────────────────────────────────────
  Future<void>    saveUserId(String id) =>
      _secure.write(key: _keyUserId, value: id);
  Future<String?> getUserId() => _secure.read(key: _keyUserId);

  // ── Preferences ───────────────────────────────────────────────────────
  Future<bool> isOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboarded) ?? false;
  }

  Future<void> setOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboarded, true);
  }

  Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyThemeMode) ?? 'system';
  }

  Future<void> setThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, mode);
  }

  // ── Clear All (Logout) ────────────────────────────────────────────────
  Future<void> clearAll() async {
    await _secure.deleteAll();
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }
}