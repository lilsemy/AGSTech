import 'dart:convert';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/vehicle.dart';
import 'package:http/http.dart' as http;

class VehicleService {
  //Wir checken, ob Equipments und/oder pickup+returnTime spezifiziert sind -> Wenn ja: URL Anpassung, um Backend Bescheid zu geben, welche Vehicle gezogen werden sollen (sowas wie /api/vehicles?pickupTime=...)
  Future<List<Vehicle>> fetchVehicles({List<int>? equipmentIds, DateTime? pickupTime, DateTime? returnTime,}) async {
    final queryParams = <String, String>{};
    if (equipmentIds != null && equipmentIds.isNotEmpty) {
      queryParams['equipments'] = equipmentIds.join(',');
    }
    //Angewählte Zeiten so vorbereiten, dass Spring sie lesen kann (da OffsetDateTime verlangt wird, müssen wir auf UTC und dann auf Iso8601 formatieren)
    if (pickupTime != null && returnTime != null) {
      queryParams['pickupTime'] = pickupTime.toUtc().toIso8601String();
      queryParams['returnTime'] = returnTime.toUtc().toIso8601String();
    }

    final uri = Uri.parse(ApiConfig.vehiclesUrl).replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(
        response.body,
      ); // turn String into List with arbitrary Dart objects

      final List<Vehicle> vehicles = [];

      for (var element in data) {
        vehicles.add(Vehicle.fromJson(element));
      }
      return vehicles;
    }
    throw Exception(
      'Fahrzeuge konnten nicht geladen werden. Status: ${response.statusCode}',
    );
  }

  Future<Vehicle> fetchVehicleByVin(String vin) async {
    final response = await http.get(Uri.parse('${ApiConfig.vehiclesUrl}/$vin'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      final Vehicle vehicle = Vehicle.fromJson(data);
      return vehicle;
    } else if (response.statusCode == 404) {
      throw Exception(
        'Fahrzeug $vin wurde nicht gefunden. Status: ${response.statusCode}',
      );
    } else {
      throw Exception(
        'Fahrzeug $vin konnte nicht geladen werden. Status: ${response.statusCode}',
      );
    }
  }
}
