import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the session token securely (iOS: Keychain, web: encrypted
/// browser storage). The token is never printed or logged.
class TokenStorage {
  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}
