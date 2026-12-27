import 'dart:convert';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/booking.dart';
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

  Future<List<Booking>> fetchBookings(String token) async {
    final response = await http.get(
      Uri.parse(bookingsUri),
      headers: headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw BookingServiceException(
      'Buchungen konnten nicht geladen werden (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Future<Booking> previewBooking({
    required String token,
    required String vin,
    int? pickupLocationId,
    int? returnLocationId,
    required DateTime pickupTime,
    required DateTime returnTime,
  }) {
    return _postBooking(
      uri: Uri.parse('$bookingsUri/preview'),
      token: token,
      body: {
        'vin': vin,
        'pickupLocationId': pickupLocationId,
        'returnLocationId': returnLocationId,
        'pickupTime': pickupTime.toUtc().toIso8601String(),
        'returnTime': returnTime.toUtc().toIso8601String(),
      },
    );
  }

  Future<Booking> createBooking({
    required String token,
    required String vin,
    int? pickupLocationId,
    int? returnLocationId,
    required DateTime pickupTime,
    required DateTime returnTime,
    double? expectedPrice,
  }) {
    return _postBooking(
      uri: Uri.parse(bookingsUri),
      token: token,
      body: {
        'vin': vin,
        'pickupLocationId': pickupLocationId,
        'returnLocationId': returnLocationId,
        'pickupTime': pickupTime.toUtc().toIso8601String(),
        'returnTime': returnTime.toUtc().toIso8601String(),
        if (expectedPrice != null) 'expectedPrice': expectedPrice,
      },
    );
  }

  Future<Booking> _postBooking({
    required Uri uri,
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final response = await http.post(
      uri,
      headers: headers(token),
      body: jsonEncode(body),
    );

    final Map<String, dynamic>? decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : null;

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Booking.fromJson(decoded!);
    }

    final errorMessage =
        (decoded?['error'] as String?) ??
        'Buchung fehlgeschlagen (HTTP ${response.statusCode}).';

    throw BookingServiceException(
      errorMessage,
      statusCode: response.statusCode,
    );
  }

  Future<Booking> cancelBooking({
    required int bookingId,
    required String token,
  }) async {
    final cancelBookingUri = Uri.parse('$bookingsUri/$bookingId/cancel');

    final response = await http.post(cancelBookingUri, headers: headers(token));

    final Map<String, dynamic>? decodedBody = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : null;

    if (response.statusCode == 200) {
      return Booking.fromJson(decodedBody!);
    }

    final errorMessage =
        (decodedBody?['error'] as String?) ??
        'Stornierung fehlgeschlagen (HTTP ${response.statusCode}).';

    throw BookingServiceException(
      errorMessage,
      statusCode: response.statusCode,
    );
  }
}
