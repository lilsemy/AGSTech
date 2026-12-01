/// Reads an integer safely from JSON (handles int, double, or null).
int parseInt(Map<String, dynamic> json, String key, {int fallback = 0}) {
  final value = json[key];
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  return value;
}

/// Reads a nullable integer safely from JSON.
int? parseNullableInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

/// Reads a double safely from JSON (handles int, double, or null).
double parseDouble(
  Map<String, dynamic> json,
  String key, {
  double fallback = 0.0,
}) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null) return parsed;
  }
  return fallback;
}

/// Reads a String safely from JSON, returning [fallback] if null.
String parseString(
  Map<String, dynamic> json,
  String key, {
  String fallback = '',
}) {
  final value = json[key];
  if (value == null) return fallback;
  return value.toString();
}

/// Reads a nullable String safely from JSON.
String? parseNullableString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  return value.toString();
}

/// Parses an ISO date string safely into DateTime?, returning null if invalid or missing.
DateTime? parseNullableDate(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}
