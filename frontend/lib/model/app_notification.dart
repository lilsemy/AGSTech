import 'package:app_frontend/model/json_parsers.dart';

/// One in-app notification of the logged-in customer
/// (from GET /api/notifications).
///
/// Called AppNotification because Flutter already has a class named
/// Notification.
class AppNotification {
  final int notificationId;

  /// e.g. BOOKING_CONFIRMED, PICKUP_REMINDER
  final String eventType;
  final String title;
  final String message;

  /// null for notifications that are not about a booking
  final int? bookingId;
  final DateTime? sentAt;

  /// null = unread
  final DateTime? readAt;

  const AppNotification({
    required this.notificationId,
    required this.eventType,
    required this.title,
    required this.message,
    this.bookingId,
    this.sentAt,
    this.readAt,
  });

  bool get isRead => readAt != null;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      notificationId: parseInt(json, 'notificationId'),
      eventType: parseString(json, 'eventType'),
      title: parseString(json, 'title'),
      message: parseString(json, 'message'),
      bookingId: parseNullableInt(json, 'bookingId'),
      sentAt: parseNullableDate(json, 'sentAt'),
      readAt: parseNullableDate(json, 'readAt'),
    );
  }
}
