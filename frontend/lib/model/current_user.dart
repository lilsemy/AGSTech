import 'package:app_frontend/model/json_parsers.dart';

/// The logged-in customer, as returned by GET /api/me.
class CurrentUser {
  final String accountType;
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phoneNumber;
  final DateTime? dateOfBirth;
  final String? licenseClass;
  final DateTime? licenseExpiryDate;

  CurrentUser({
    required this.accountType,
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.dateOfBirth,
    this.licenseClass,
    this.licenseExpiryDate,
  });

  factory CurrentUser.fromJson(Map<String, dynamic> json) {
    return CurrentUser(
      accountType: parseString(json, 'accountType'),
      id: parseInt(json, 'id'),
      email: parseString(json, 'email'),
      firstName: parseString(json, 'firstName'),
      lastName: parseString(json, 'lastName'),
      phoneNumber: parseNullableString(json, 'phoneNumber'),
      dateOfBirth: parseNullableDate(json, 'dateOfBirth'),
      licenseClass: parseNullableString(json, 'licenseClass'),
      licenseExpiryDate: parseNullableDate(json, 'licenseExpiryDate'),
    );
  }
}
