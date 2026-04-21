import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the signed-in user snapshot for the static demo (no remote session).
class AuthService {
  static const _userKey = 'safedonate_user_json';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveUserJson(String jsonStr) => _storage.write(key: _userKey, value: jsonStr);

  Future<String?> readUserJson() => _storage.read(key: _userKey);

  Future<void> clearUser() => _storage.delete(key: _userKey);

  /// Decode JWT payload (middle segment) when a token is available (e.g. deep link OAuth).
  Map<String, dynamic>? decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      return json.decode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
