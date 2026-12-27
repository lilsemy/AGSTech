import 'package:app_frontend/model/json_parsers.dart';

class Booking {
  final int? bookingId;
  final String vin;
  final int? pickupLocationId;
  final int? returnLocationId;
  final DateTime? pickupTime;
  final DateTime? returnTime;
  final DateTime? bookingDate;
  final String? status;
  final double dailyPrice;
  final int rentalDays;
  final double basePrice;
  final double discountAmount;
  final double totalPrice;

  const Booking({
    this.bookingId,
    required this.vin,
    this.pickupLocationId,
    this.returnLocationId,
    this.pickupTime,
    this.returnTime,
    this.bookingDate,
    this.status,
    required this.dailyPrice,
    required this.rentalDays,
    required this.basePrice,
    required this.discountAmount,
    required this.totalPrice,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      bookingId: parseNullableInt(json, 'bookingId'),
      vin: parseString(json, 'vin'),
      pickupLocationId: parseNullableInt(json, 'pickupLocationId'),
      returnLocationId: parseNullableInt(json, 'returnLocationId'),
      pickupTime: parseNullableDate(json, 'pickupTime'),
      returnTime: parseNullableDate(json, 'returnTime'),
      bookingDate: parseNullableDate(json, 'bookingDate'),
      status: parseNullableString(json, 'status'),
      dailyPrice: parseDouble(json, 'dailyPrice'),
      rentalDays: parseInt(json, 'rentalDays'),
      basePrice: parseDouble(json, 'basePrice'),
      discountAmount: parseDouble(json, 'discountAmount'),
      totalPrice: parseDouble(json, 'totalPrice'),
    );
  }
}
