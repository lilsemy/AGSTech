import 'dart:async';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/equipment.dart';
import 'package:app_frontend/model/vehicle.dart';
import 'package:app_frontend/service/equipment_service.dart';
import 'package:app_frontend/service/vehicle_service.dart';
import 'package:flutter/material.dart';

class MyAppState extends ChangeNotifier {
  // User state
  bool _isLoggedIn = false;
  bool _isEmployee = false;
  String _username = '';

  // Services
  final VehicleService _vehicleService = VehicleService();
  final EquipmentService _equipmentService = EquipmentService();

  // Vehicle list state
  List<Vehicle> _vehicles = [];
  bool _isLoadingVehicles = false;
  String? _vehiclesError;

  // Single selected vehicle state
  Vehicle? _selectedVehicle;
  bool _isLoadingSelectedVehicle = false;
  String? _selectedVehicleError;

  // Equipments & filter states
  List<Equipment> _equipments = [];
  bool _isLoadingEquipments = false;
  String? _equipmentsError;
  final List<int> _selectedEquipmentIds = [];
  double? _maxPrice;
  final Set<String> _selectedTransmissions = {};
  final Set<String> _selectedFuelTypes = {};
  final Set<String> _selectedVehicleClasses = {};

// --- Getters ---

  bool get isLoggedIn => _isLoggedIn;
  bool get isEmployee => _isEmployee;
  String get username => _username;

  /// Vehicle Getter: Selected alle Vehicle, die folgende Bedingungen erfüllen
  /// Sind jeweilige Filter ausgewählt? Erfüllen die Autos diese?
  /// If not: False -> Auto nicht in Liste laden
  List<Vehicle> get vehicles {
    return List.unmodifiable(
      _vehicles.where((v) {
        if (_maxPrice != null && v.dailyPrice > _maxPrice!) return false;
        if (_selectedTransmissions.isNotEmpty &&
            !_selectedTransmissions.contains(v.transmission)) {
          return false;
        }
        if (_selectedFuelTypes.isNotEmpty &&
            !_selectedFuelTypes.contains(v.fuelType)) {
          return false;
        }
        if (_selectedVehicleClasses.isNotEmpty &&
            !_selectedVehicleClasses.contains(v.vehicleClass)) {
          return false;
        }
        return true;
      }),
    );
  }

  bool get isLoadingVehicles => _isLoadingVehicles;
  String? get vehiclesError => _vehiclesError;

  double? get maxPrice => _maxPrice;
  Set<String> get selectedTransmissions =>
      Set.unmodifiable(_selectedTransmissions);
  Set<String> get selectedFuelTypes => Set.unmodifiable(_selectedFuelTypes);
  Set<String> get selectedVehicleClasses =>
      Set.unmodifiable(_selectedVehicleClasses);

  List<String> get availableTransmissions =>
      _distinctSorted((v) => v.transmission);
  List<String> get availableFuelTypes => _distinctSorted((v) => v.fuelType);
  List<String> get availableVehicleClasses =>
      _distinctSorted((v) => v.vehicleClass);


  ///Geht durch alle Vehicles und erstellt eine Liste nach übergebenen Attribut (also z.B. alle Getriebetypen)
  ///Alle leeren Typen werden rausgeschnitten, dann Duplikate gelöscht durch Umwandlung in Set und dann als Liste alphabetisch sortiert ausgegeben
  List<String> _distinctSorted(String Function(Vehicle) selector) {
    final values = _vehicles
        .map(selector)
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return List.unmodifiable(values);
  }

  //Es wird durch alle Vehicles gestept und der höchste dailyPrice gesucht, der dann entsprechend als max-Value bei der Filterung verfügbar ist
  double get maxVehiclePrice {
    if (_vehicles.isEmpty) return 200.0;
    final max = _vehicles
        .map((v) => v.dailyPrice)
        .reduce((a, b) => a > b ? a : b)
        .ceilToDouble();
    return max > 0 ? max : 200.0;
  }

  Vehicle? get selectedVehicle => _selectedVehicle;
  bool get isLoadingSelectedVehicle => _isLoadingSelectedVehicle;
  String? get selectedVehicleError => _selectedVehicleError;

  List<Equipment> get equipments => List.unmodifiable(_equipments);
  bool get isLoadingEquipments => _isLoadingEquipments;
  String? get equipmentsError => _equipmentsError;
  List<int> get selectedEquipmentIds =>
      List.unmodifiable(_selectedEquipmentIds);

  // --- User Methods ---

  void login(String user) {
    final trimmedUser = user.trim();
    if (trimmedUser.isNotEmpty) {
      _username = trimmedUser;
      _isLoggedIn = true;
      notifyListeners();
    }
  }

  void logout() {
    _isLoggedIn = false;
    _isEmployee = false;
    _username = '';

    _selectedVehicle = null;
    _selectedVehicleError = null;
    _isLoadingSelectedVehicle = false;

    _vehiclesError = null;
    _equipmentsError = null;
    _selectedEquipmentIds.clear();
    _maxPrice = null;
    _selectedTransmissions.clear();
    _selectedFuelTypes.clear();
    _selectedVehicleClasses.clear();

    notifyListeners();
  }

  // --- Vehicle Methods ---

  Future<void> loadVehicles() async {
    _isLoadingVehicles = true;
    _vehiclesError = null;
    notifyListeners();

    try {
      debugPrint('Fetching vehicles from: ${ApiConfig.vehiclesUrl}');
      _vehicles = await _vehicleService.fetchVehicles(
        equipmentIds: _selectedEquipmentIds,
      );
      debugPrint('Loaded ${_vehicles.length} vehicles');
    } catch (e, stackTrace) {
      _vehiclesError = e.toString();
      debugPrint('Error loading vehicles: $e');
      debugPrint('StackTrace: $stackTrace');
    } finally {
      _isLoadingVehicles = false;
      notifyListeners();
    }
  }

  Future<void> loadVehicleByVin(String vin) async {
    _selectedVehicle = null; // vorheriges entfernen
    _selectedVehicleError = null;
    _isLoadingSelectedVehicle = true;
    notifyListeners();

    try {
      _selectedVehicle = await _vehicleService.fetchVehicleByVin(vin);
    } catch (e) {
      _selectedVehicleError = e.toString();
      debugPrint('Error loading vehicle $vin: $e');
    } finally {
      _isLoadingSelectedVehicle = false;
      notifyListeners();
    }
  }

  // --- Equipment & Filter Methods ---

  Future<void> loadEquipments() async {
    _isLoadingEquipments = true;
    _equipmentsError = null;
    notifyListeners();

    try {
      _equipments = await _equipmentService.fetchEquipments();
    } catch (e) {
      _equipmentsError = e.toString();
      debugPrint('Error loading equipments: $e');
    } finally {
      _isLoadingEquipments = false;
      notifyListeners();
    }
  }

  void toggleEquipmentFilter(int equipmentId) {
    if (_selectedEquipmentIds.contains(equipmentId)) {
      _selectedEquipmentIds.remove(equipmentId);
    } else {
      _selectedEquipmentIds.add(equipmentId);
    }
    unawaited(loadVehicles());
  }

  void setMaxPrice(double value) {
    _maxPrice = value >= maxVehiclePrice ? null : value;
    notifyListeners();
  }

  void toggleTransmissionFilter(String value) =>
      _toggleFilter(_selectedTransmissions, value);

  void toggleFuelTypeFilter(String value) =>
      _toggleFilter(_selectedFuelTypes, value);

  void toggleVehicleClassFilter(String value) =>
      _toggleFilter(_selectedVehicleClasses, value);

  ///Prüft, ob angewählter Filter bereits angewählt war
  ///Wenn ja: Entfernt Filter aus Filterliste
  ///Wenn nicht: Fügt diesen hinzu
  void _toggleFilter(Set<String> target, String value) {
    if (target.contains(value)){
    target.remove(value);
    }
    else {
      target.add(value);
    }
    notifyListeners();
  }

  void resetFilters() {
    _maxPrice = null;
    _selectedTransmissions.clear();
    _selectedFuelTypes.clear();
    _selectedVehicleClasses.clear();
    if (_selectedEquipmentIds.isNotEmpty) {
      _selectedEquipmentIds.clear();
      unawaited(loadVehicles());
    } else {
      notifyListeners();
    }
  }

}
