import 'dart:async';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/current_user.dart';
import 'package:app_frontend/model/equipment.dart';
import 'package:app_frontend/model/vehicle.dart';
import 'package:app_frontend/service/auth_service.dart';
import 'package:app_frontend/service/equipment_service.dart';
import 'package:app_frontend/service/token_storage.dart';
import 'package:app_frontend/service/vehicle_service.dart';
import 'package:flutter/material.dart';

class MyAppState extends ChangeNotifier {
  // User state
  bool _isLoggedIn = false;
  bool _isEmployee = false;
  String _username = '';
  CurrentUser? _currentUser;
  bool _isCheckingSession = true; // true until tryRestoreSession() is done

  // Services
  final AuthService _authService = AuthService();
  final TokenStorage _tokenStorage = TokenStorage();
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

  // Equipments & filter state
  List<Equipment> _equipments = [];
  bool _isLoadingEquipments = false;
  String? _equipmentsError;
  final List<int> _selectedEquipmentIds = [];

  // --- Getters ---

  bool get isLoggedIn => _isLoggedIn;
  bool get isEmployee => _isEmployee;
  String get username => _username;
  CurrentUser? get currentUser => _currentUser;
  bool get isCheckingSession => _isCheckingSession;

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  bool get isLoadingVehicles => _isLoadingVehicles;
  String? get vehiclesError => _vehiclesError;

  Vehicle? get selectedVehicle => _selectedVehicle;
  bool get isLoadingSelectedVehicle => _isLoadingSelectedVehicle;
  String? get selectedVehicleError => _selectedVehicleError;

  List<Equipment> get equipments => List.unmodifiable(_equipments);
  bool get isLoadingEquipments => _isLoadingEquipments;
  String? get equipmentsError => _equipmentsError;
  List<int> get selectedEquipmentIds =>
      List.unmodifiable(_selectedEquipmentIds);

  // --- User Methods ---

  /// Called once on app start: if a token is stored, asks /api/me whether
  /// it is still valid. Valid -> logged in. 401 -> token is deleted.
  /// Backend not reachable -> token is kept (may still be valid), but the
  /// user sees the login screen.
  Future<void> tryRestoreSession() async {
    try {
      final token = await _tokenStorage.readToken();
      if (token != null) {
        _setUser(await _authService.fetchMe(token));
      }
    } on AuthException catch (e) {
      if (e.isNotLoggedIn) {
        await _tokenStorage.deleteToken();
      }
    } catch (e) {
      debugPrint('Session check failed: ${e.runtimeType}');
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  /// Logs in at the backend, stores the token securely and loads the
  /// user via /api/me. Throws [AuthException] if the backend rejects it,
  /// or another exception if the server is not reachable.
  Future<void> login(String email, String password) async {
    final token = await _authService.login(email.trim(), password);
    await _tokenStorage.saveToken(token);

    try {
      _setUser(await _authService.fetchMe(token));
    } catch (_) {
      // Logged in, but /me failed: don't keep a half-working session.
      await _tokenStorage.deleteToken();
      rethrow;
    }
  }

  /// Creates a new customer account at the backend. Does not log in –
  /// call [login] afterwards. Throws [AuthException] on 400, e.g. when
  /// the email is already in use.
  Future<void> register(Map<String, dynamic> data) async {
    await _authService.register(data);
  }

  void _setUser(CurrentUser user) {
    _currentUser = user;
    _username = user.firstName;
    _isLoggedIn = true;
    notifyListeners();
  }

  /// Logs out right away in the app. In the background, the stored token
  /// is deleted and the backend is told to end the session.
  void logout() {
    unawaited(_endSession());

    _isLoggedIn = false;
    _isEmployee = false;
    _username = '';
    _currentUser = null;

    _selectedVehicle = null;
    _selectedVehicleError = null;
    _isLoadingSelectedVehicle = false;

    _vehiclesError = null;
    _equipmentsError = null;
    _selectedEquipmentIds.clear();

    notifyListeners();
  }

  Future<void> _endSession() async {
    try {
      String? token;
      try {
        token = await _tokenStorage.readToken();
      } finally {
        // Always delete locally, even if the backend can't be reached.
        await _tokenStorage.deleteToken();
      }
      if (token != null) {
        await _authService.logout(token);
      }
    } catch (e) {
      debugPrint('Logout request failed: ${e.runtimeType}');
    }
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
}
