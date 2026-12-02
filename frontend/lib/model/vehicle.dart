import 'package:app_frontend/model/json_parsers.dart';

class Vehicle {
  final String vin;
  final String licensePlate;
  final int mileage;
  final String brand;
  final String model;
  final String vehicleClass;
  final String fuelType;
  final int seats;
  final int? trunkCapacity;
  final String? imageUrl;
  final String? status;
  final double dailyPrice;
  final String? color;
  final int? power;
  final String transmission;
  final String driveType;
  final DateTime? inspectionExpiryDate;
  final int? locationId;

  Vehicle({
    required this.vin,
    required this.licensePlate,
    required this.mileage,
    required this.brand,
    required this.model,
    required this.vehicleClass,
    required this.fuelType,
    required this.seats,
    this.trunkCapacity,
    this.imageUrl,
    this.status,
    required this.dailyPrice,
    this.color,
    this.power,
    required this.transmission,
    required this.driveType,
    this.inspectionExpiryDate,
    this.locationId,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      vin: parseString(json, 'vin'),
      licensePlate: parseString(json, 'licensePlate'),
      mileage: parseInt(json, 'mileage'),
      brand: parseString(json, 'brand'),
      model: parseString(json, 'model'),
      vehicleClass: parseString(json, 'vehicleClass'),
      fuelType: parseString(json, 'fuelType'),
      seats: parseInt(json, 'seats'),
      trunkCapacity: parseNullableInt(json, 'trunkCapacity'),
      imageUrl: parseNullableString(json, 'imageUrl'),
      status: parseNullableString(json, 'status'),
      dailyPrice: parseDouble(json, 'dailyPrice'),
      color: parseNullableString(json, 'color'),
      power: parseNullableInt(json, 'power'),
      transmission: parseString(json, 'transmission'),
      driveType: parseString(json, 'driveType'),
      inspectionExpiryDate: parseNullableDate(json, 'inspectionExpiryDate'),
      locationId: parseNullableInt(json, 'locationId'),
    );
  }
}
