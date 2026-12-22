import 'dart:convert';

import 'package:app_frontend/config/api_config.dart';
// import 'package:app_frontend/model/booking.dart';
import 'package:http/http.dart' as http;

class BookingServiceException implements Exception {
  final String message;
  final int? statusCode;

  BookingServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class BookingService {
  static const String bookingsUri = ApiConfig.bookingsUrl;

  Map<String, String> headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  // Future<Booking> cancelBooking({
  //   required int bookingId,
  //   required String token,
  // }) async {
  //   final cancelBookingUri = Uri.parse('$bookingsUri/$bookingId/cancel');

  //   final response = await http.post(cancelBookingUri, headers: headers(token));

  //   final Map<String, dynamic> decodedBody = response.body.isNotEmpty
  //       ? jsonDecode(response.body)
  //       : null;

  //   if (response.statusCode == 200) {
  //     return Booking.fromJson(decodedBody);
  //   }

  //   final errorMessage =
  //       (decodedBody['error'] as String?) ??
  //       'Stornierung fehlgeschlagen (HTTP ${response.statusCode}).';

  //   throw BookingServiceException(
  //     errorMessage,
  //     statusCode: response.statusCode,
  //   );
  // }
}
