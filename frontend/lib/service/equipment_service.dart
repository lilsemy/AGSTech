import 'dart:convert';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/equipment.dart';
import 'package:http/http.dart' as http;

class EquipmentService {
  //Learning: Unterstrich am Anfang von einer Variable macht sie private

  Future<List<Equipment>> fetchEquipments() async {
    final response = await http.get(Uri.parse(ApiConfig.equipmentsUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      final List<Equipment> equipments = [];

      for (var element in data) {
        equipments.add(Equipment.fromJson(element));
      }
      return equipments;
    }
    throw Exception(
      'Equipments konnten nicht geladen werden. Status: ${response.statusCode}',
    );
  }
}
