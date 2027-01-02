import 'dart:convert';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/app_notification.dart';
import 'package:http/http.dart' as http;

class NotificationServiceException implements Exception {
  final String message;
  final int? statusCode;

  NotificationServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Calls the /api/notifications endpoints. The backend only ever returns the
/// notifications of the user the token belongs to.
class NotificationService {
  static const String notificationsUri = ApiConfig.notificationsUrl;

  Map<String, String> headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  /// All notifications, newest first.
  Future<List<AppNotification>> fetchNotifications(String token) async {
    final response = await http.get(
      Uri.parse(notificationsUri),
      headers: headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw _error(response, 'Benachrichtigungen konnten nicht geladen werden');
  }

  /// Number of unread notifications (for the badge).
  Future<int> fetchUnreadCount(String token) async {
    final response = await http.get(
      Uri.parse('$notificationsUri/unread-count'),
      headers: headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['count'] as num?)?.toInt() ?? 0;
    }

    throw _error(response, 'Anzahl ungelesener Benachrichtigungen unbekannt');
  }

  /// Marks one notification as read and returns it as the backend has it now.
  Future<AppNotification> markAsRead({
    required String token,
    required int notificationId,
  }) async {
    final response = await http.post(
      Uri.parse('$notificationsUri/$notificationId/read'),
      headers: headers(token),
    );

    if (response.statusCode == 200) {
      return AppNotification.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw _error(
      response,
      'Benachrichtigung konnte nicht als gelesen markiert werden',
    );
  }

  /// Marks all notifications as read. Returns how many were changed.
  Future<int> markAllAsRead(String token) async {
    final response = await http.post(
      Uri.parse('$notificationsUri/read-all'),
      headers: headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['updated'] as num?)?.toInt() ?? 0;
    }

    throw _error(
      response,
      'Benachrichtigungen konnten nicht als gelesen markiert werden',
    );
  }

  /// Uses the backend's { "error": "..." } text if there is one.
  /// The status code is kept so the caller can react to 401 (log out).
  NotificationServiceException _error(http.Response response, String fallback) {
    String? backendMessage;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        backendMessage = decoded['error'] as String?;
      }
    } catch (_) {
      // body was empty or not JSON -> use the fallback text
    }
    return NotificationServiceException(
      backendMessage ?? '$fallback (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }
}
