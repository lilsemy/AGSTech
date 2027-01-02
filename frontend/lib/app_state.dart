import 'dart:async';

import 'package:app_frontend/config/api_config.dart';
import 'package:app_frontend/model/app_notification.dart';
import 'package:app_frontend/model/booking.dart';
import 'package:app_frontend/model/current_user.dart';
import 'package:app_frontend/model/equipment.dart';
import 'package:app_frontend/model/vehicle.dart';
import 'package:app_frontend/service/auth_service.dart';
import 'package:app_frontend/service/booking_service.dart';
import 'package:app_frontend/service/equipment_service.dart';
import 'package:app_frontend/service/notification_service.dart';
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
  final BookingService _bookingService = BookingService();
  final TokenStorage _tokenStorage = TokenStorage();
  final VehicleService _vehicleService = VehicleService();
  final EquipmentService _equipmentService = EquipmentService();
  final NotificationService _notificationService = NotificationService();

  // Vehicle list state
  List<Vehicle> _vehicles = [];
  bool _isLoadingVehicles = false;
  String? _vehiclesError;

  // Single selected vehicle state
  Vehicle? _selectedVehicle;
  bool _isLoadingSelectedVehicle = false;
  String? _selectedVehicleError;

  // Bookings state
  List<Booking> _bookings = [];
  bool _isLoadingBookings = false;

  // Notifications state (customers only)
  List<AppNotification> _notifications = [];
  bool _isLoadingNotifications = false;
  String? _notificationsError;
  int _unreadNotificationCount = 0;

  // Equipments & filter states
  List<Equipment> _equipments = [];
  bool _isLoadingEquipments = false;
  String? _equipmentsError;
  final List<int> _selectedEquipmentIds = [];
  double? _maxPrice;
  final Set<String> _selectedTransmissions = {};
  final Set<String> _selectedFuelTypes = {};
  final Set<String> _selectedVehicleClasses = {};
  DateTime? _pickupTime;
  DateTime? _returnTime;

  // --- Getters ---

  bool get isLoggedIn => _isLoggedIn;
  bool get isEmployee => _isEmployee;
  String get username => _username;
  CurrentUser? get currentUser => _currentUser;
  bool get isCheckingSession => _isCheckingSession;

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
  DateTime? get pickupTime => _pickupTime;
  DateTime? get returnTime => _returnTime;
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
    final values =
        _vehicles.map(selector).where((s) => s.isNotEmpty).toSet().toList()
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

  //Die geholten Bookings bekommen eine Prio für die Sortierung
  List<Booking> get bookings {
    int statusPriority(String? status) => switch (status) {
      'ACTIVE' => 0,
      'RESERVED' => 1,
      _ => 2,
    };

    //Einsortierung -> erst Prio und dann Datum -> falls kein Abholdatum vorhanden -> Buchungsdatum -> Falls auch null 1.1.1970 (Beginn UNIX Zeit)
    final sorted = List<Booking>.from(_bookings)
      ..sort((a, b) {
        final prioDiff =
            statusPriority(a.status).compareTo(statusPriority(b.status));
        if (prioDiff != 0) return prioDiff;

        final dateA = a.pickupTime ?? a.bookingDate ?? DateTime(1970);
        final dateB = b.pickupTime ?? b.bookingDate ?? DateTime(1970);
        return dateA.compareTo(dateB);
      });
    return List.unmodifiable(sorted);
  }

  bool get isLoadingBookings => _isLoadingBookings;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  bool get isLoadingNotifications => _isLoadingNotifications;
  String? get notificationsError => _notificationsError;
  int get unreadNotificationCount => _unreadNotificationCount;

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
    _isEmployee = (user.accountType.toLowerCase() == 'employee' ? true : false);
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
    _bookings = [];
    _isLoadingBookings = false;
    _notifications = [];
    _isLoadingNotifications = false;
    _notificationsError = null;
    _unreadNotificationCount = 0;
    _selectedEquipmentIds.clear();
    _maxPrice = null;
    _selectedTransmissions.clear();
    _selectedFuelTypes.clear();
    _selectedVehicleClasses.clear();
    _pickupTime = null;
    _returnTime = null;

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
        pickupTime: _pickupTime,
        returnTime: _returnTime,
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

  void setPickupTime(DateTime value) {
    _pickupTime = value;
    if (_returnTime == null || !_pickupTime!.isBefore(_returnTime!)) {
      _returnTime = value.add(const Duration(days: 1));
    }
    unawaited(loadVehicles());
  }

  void setReturnTime(DateTime value) {
    if (_pickupTime != null && !value.isAfter(_pickupTime!)) return;
    _returnTime = value;
    if (_pickupTime != null) {
      unawaited(loadVehicles());
    } else {
      notifyListeners();
    }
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
    if (target.contains(value)) {
      target.remove(value);
    } else {
      target.add(value);
    }
    notifyListeners();
  }

  void resetFilters() {
    final hadBackendFilters =
        _selectedEquipmentIds.isNotEmpty ||
        _pickupTime != null ||
        _returnTime != null;
    _maxPrice = null;
    _selectedTransmissions.clear();
    _selectedFuelTypes.clear();
    _selectedVehicleClasses.clear();
    _pickupTime = null;
    _returnTime = null;
    if (hadBackendFilters) {
      _selectedEquipmentIds.clear();
      unawaited(loadVehicles());
    } else {
      notifyListeners();
    }
  }

  Future<Booking> previewBooking(Vehicle vehicle) async {
    final token = await _tokenStorage.readToken();
    if (token == null) {
      throw BookingServiceException('Bitte zuerst einloggen.');
    }
    if (_pickupTime == null || _returnTime == null) {
      throw BookingServiceException('Bitte Abhol- und Rückgabezeit wählen.');
    }
    return _bookingService.previewBooking(
      token: token,
      vin: vehicle.vin,
      pickupLocationId: vehicle.locationId,
      returnLocationId: vehicle.locationId,
      pickupTime: _pickupTime!,
      returnTime: _returnTime!,
    );
  }

  Future<Booking> confirmBooking(Vehicle vehicle, Booking preview) async {
    final token = await _tokenStorage.readToken();
    if (token == null) {
      throw BookingServiceException('Bitte zuerst einloggen.');
    }
    final booking = await _bookingService.createBooking(
      token: token,
      vin: vehicle.vin,
      pickupLocationId: preview.pickupLocationId,
      returnLocationId: preview.returnLocationId,
      pickupTime: preview.pickupTime!,
      returnTime: preview.returnTime!,
      expectedPrice: preview.totalPrice,
    );
    unawaited(loadVehicles());
    unawaited(refreshUnreadNotificationCount()); // booking confirmation
    return booking;
  }

  Future<void> loadBookings() async {
    _isLoadingBookings = true;
    notifyListeners();

    try {
      final token = await _tokenStorage.readToken();
      if (token == null) {
        _bookings = [];
        return;
      }
      _bookings = await _bookingService.fetchBookings(token);
    } catch (e) {
      debugPrint('Error loading bookings: $e');
    } finally {
      _isLoadingBookings = false;
      notifyListeners();
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    final token = await _tokenStorage.readToken();
    if (token == null) {
      throw BookingServiceException('Bitte zuerst einloggen.');
    }
    await _bookingService.cancelBooking(bookingId: bookingId, token: token);
    unawaited(loadBookings());
    unawaited(loadVehicles());
    unawaited(refreshUnreadNotificationCount()); // cancellation notice
  }

  // --- Notification Methods (customers only) ---
  // On 401 the session has expired: the user is logged out (token deleted).
  // Screens check isLoggedIn afterwards and show the login screen.

  /// Loads all notifications, newest first.
  Future<void> loadNotifications() async {
    if (!_isLoggedIn || _isEmployee) return;
    _isLoadingNotifications = true;
    _notificationsError = null;
    notifyListeners();

    try {
      final token = await _tokenStorage.readToken();
      if (token == null) {
        _notifications = [];
        return;
      }
      _notifications = await _notificationService.fetchNotifications(token);
      _unreadNotificationCount = _notifications.where((n) => !n.isRead).length;
    } on NotificationServiceException catch (e) {
      if (e.statusCode == 401) {
        logout();
        return;
      }
      _notificationsError = e.message;
    } catch (e) {
      debugPrint('Error loading notifications: ${e.runtimeType}');
      _notificationsError = 'Benachrichtigungen konnten nicht geladen werden.';
    } finally {
      _isLoadingNotifications = false;
      notifyListeners();
    }
  }

  /// Updates only the unread count (for the bell badge). Errors are ignored,
  /// the badge just keeps its old number.
  Future<void> refreshUnreadNotificationCount() async {
    if (!_isLoggedIn || _isEmployee) return;
    try {
      final token = await _tokenStorage.readToken();
      if (token == null) return;
      _unreadNotificationCount = await _notificationService.fetchUnreadCount(
        token,
      );
      notifyListeners();
    } on NotificationServiceException catch (e) {
      if (e.statusCode == 401) logout();
    } catch (e) {
      debugPrint('Error loading unread count: ${e.runtimeType}');
    }
  }

  /// Marks one notification as read. Throws [NotificationServiceException]
  /// if the backend refuses (except 401, which logs out).
  Future<void> markNotificationAsRead(AppNotification notification) async {
    if (notification.isRead) return;
    final token = await _tokenStorage.readToken();
    if (token == null) return;
    try {
      final updated = await _notificationService.markAsRead(
        token: token,
        notificationId: notification.notificationId,
      );
      _notifications = [
        for (final n in _notifications)
          n.notificationId == updated.notificationId ? updated : n,
      ];
      _unreadNotificationCount = _notifications.where((n) => !n.isRead).length;
      notifyListeners();
    } on NotificationServiceException catch (e) {
      if (e.statusCode == 401) {
        logout();
        return;
      }
      rethrow;
    }
  }

  /// Finds a booking of the logged-in customer plus its vehicle name, to open
  /// the booking details from a notification. Reloads the bookings first, so
  /// the status is current. Returns null if the booking isn't found.
  Future<({Booking booking, String vehicleTitle})?> findBookingWithTitle(
    int bookingId,
  ) async {
    await loadBookings();
    final booking = _bookings
        .where((b) => b.bookingId == bookingId)
        .firstOrNull;
    if (booking == null) return null;

    // The vehicle list may be filtered, so ask the backend if it's not there.
    var vehicle = _vehicles.where((v) => v.vin == booking.vin).firstOrNull;
    if (vehicle == null) {
      try {
        vehicle = await _vehicleService.fetchVehicleByVin(booking.vin);
      } catch (e) {
        debugPrint('Error loading vehicle for booking: ${e.runtimeType}');
      }
    }
    final title = vehicle != null
        ? '${vehicle.brand} ${vehicle.model}'
        : booking.vin;
    return (booking: booking, vehicleTitle: title);
  }

  /// Marks all notifications as read, then reloads the list.
  Future<void> markAllNotificationsAsRead() async {
    final token = await _tokenStorage.readToken();
    if (token == null) return;
    try {
      await _notificationService.markAllAsRead(token);
    } on NotificationServiceException catch (e) {
      if (e.statusCode == 401) {
        logout();
        return;
      }
      rethrow;
    }
    await loadNotifications();
  }
}
