import 'package:app_frontend/model/json_parsers.dart';

class Equipment {
  final int equipmentId;
  final String name;
  final String? description;

  Equipment({required this.equipmentId, required this.name, this.description});

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      equipmentId: parseInt(json, 'equipmentId'),
      name: parseString(json, 'name'),
      description: parseNullableString(json, 'description'),
    );
  }
}
