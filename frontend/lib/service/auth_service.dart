import 'dart:convert';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/current_user.dart';
import 'package:http/http.dart' as http;

/// Thrown when the backend rejects an auth request.
/// [code] is the backend's "error" value, e.g. INVALID_CREDENTIALS,
/// NOT_LOGGED_IN, or a message like "Email already in use".
class AuthException implements Exception {
  final int statusCode;
  final String code;

  AuthException(this.statusCode, this.code);

  bool get isInvalidCredentials => code == 'INVALID_CREDENTIALS';
  bool get isNotLoggedIn => statusCode == 401;

  @override
  String toString() => 'AuthException($statusCode, $code)';
}

/// HTTP calls for login, registration, /me and logout.
/// Never logs tokens, passwords or response bodies.
class AuthService {
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Map<String, String> _authHeaders(String token) => {
    'Authorization': 'Bearer $token',
  };

  /// Returns the session token.
  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse(ApiConfig.loginUrl),
      headers: _jsonHeaders,
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final token = _decodeObject(response)['token'];
      if (token is String && token.isNotEmpty) return token;
    }
    throw _toException(response);
  }

  /// [data] holds the registration fields as listed in the API
  /// (dates already as YYYY-MM-DD). Returns the new customerId.
  Future<int?> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(ApiConfig.registerUrl),
      headers: _jsonHeaders,
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      final id = _decodeObject(response)['customerId'];
      return id is num ? id.toInt() : null;
    }
    throw _toException(response);
  }

  Future<CurrentUser> fetchMe(String token) async {
    final response = await http.get(
      Uri.parse(ApiConfig.meUrl),
      headers: _authHeaders(token),
    );

    if (response.statusCode == 200) {
      return CurrentUser.fromJson(_decodeObject(response));
    }
    throw _toException(response);
  }

  /// The backend always answers 200, even for an invalid token.
  Future<void> logout(String? token) async {
    await http.post(
      Uri.parse(ApiConfig.logoutUrl),
      headers: token == null ? null : _authHeaders(token),
    );
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // fall through
    }
    return {};
  }

  AuthException _toException(http.Response response) {
    final error = _decodeObject(response)['error'];
    return AuthException(
      response.statusCode,
      error is String && error.isNotEmpty ? error : 'UNKNOWN_ERROR',
    );
  }
}
