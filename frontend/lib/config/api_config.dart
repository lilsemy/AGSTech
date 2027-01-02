class ApiConfig {
  static const String baseUrl = 'http://localhost:8080/api';

  static const String loginUrl = '$baseUrl/auth/login';
  static const String registerUrl = '$baseUrl/auth/register';
  static const String logoutUrl = '$baseUrl/auth/logout';
  static const String meUrl = '$baseUrl/me';
  static const String vehiclesUrl = '$baseUrl/vehicles';
  static const String equipmentsUrl = '$baseUrl/equipments';
  static const String bookingsUrl = '$baseUrl/bookings';
  static const String notificationsUrl = '$baseUrl/notifications';
}
