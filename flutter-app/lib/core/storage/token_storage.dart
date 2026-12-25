import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';
  static const String _emailKey = 'auth_email';
  static const String _passwordKey = 'auth_password';

  static Future<String?> readToken() async {
    try {
      final token = await _secure.read(key: _tokenKey);
      if (token != null && token.isNotEmpty) {
        await _removeLegacyToken();
        return token;
      }
    } catch (_) {}

    // One-time migration from the old plaintext SharedPreferences fallback.
    try {
      final prefs = await SharedPreferences.getInstance();
      final legacy = prefs.getString(_tokenKey);
      if (legacy == null || legacy.isEmpty) return null;

      try {
        await _secure.write(key: _tokenKey, value: legacy);
      } catch (_) {}
      await prefs.remove(_tokenKey);
      return legacy;
    } catch (_) {}
    return null;
  }

  static Future<void> writeToken(String token) async {
    try {
      await _secure.write(key: _tokenKey, value: token);
    } catch (_) {}
    await _removeLegacyToken();
  }

  static Future<void> deleteToken() async {
    try {
      await _secure.delete(key: _tokenKey);
    } catch (_) {}
    await _removeLegacyToken();
  }

  static Future<void> _removeLegacyToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_tokenKey)) {
        await prefs.remove(_tokenKey);
      }
    } catch (_) {}
  }

  static Future<void> saveCredentials(String email, String password) async {
    try {
      await _secure.write(key: _emailKey, value: email);
      await _secure.write(key: _passwordKey, value: password);
    } catch (_) {}
  }

  static Future<String?> readEmail() async {
    try {
      return await _secure.read(key: _emailKey);
    } catch (_) {}
    return null;
  }

  static Future<String?> readPassword() async {
    try {
      return await _secure.read(key: _passwordKey);
    } catch (_) {}
    return null;
  }

  static Future<void> clearCredentials() async {
    try {
      await _secure.delete(key: _emailKey);
      await _secure.delete(key: _passwordKey);
    } catch (_) {}
  }
}
