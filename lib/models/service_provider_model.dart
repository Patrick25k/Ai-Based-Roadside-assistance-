/// Represents a service provider (mechanic/tow service).
class ServiceProvider {
  final String id;
  final String userId;
  final String businessName;
  final String specialization;
  final double latitude;
  final double longitude;
  final double rating;
  final int completedJobs;
  final bool isAvailable;
  final String phoneNumber;
  final List<String> services;

  const ServiceProvider({
    required this.id,
    required this.userId,
    required this.businessName,
    required this.specialization,
    required this.latitude,
    required this.longitude,
    this.rating = 0.0,
    this.completedJobs = 0,
    this.isAvailable = true,
    required this.phoneNumber,
    this.services = const [],
  });

  factory ServiceProvider.fromMap(Map<String, dynamic> map, String id) {
    return ServiceProvider(
      id: id,
      userId: map['userId'] ?? '',
      businessName: map['businessName'] ?? '',
      specialization: map['specialization'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      completedJobs: map['completedJobs'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      phoneNumber: map['phoneNumber'] ?? '',
      services: List<String>.from(map['services'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'businessName': businessName,
      'specialization': specialization,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'completedJobs': completedJobs,
      'isAvailable': isAvailable,
      'phoneNumber': phoneNumber,
      'services': services,
    };
  }

  /// Create a copy with modified fields.
  ServiceProvider copyWith({
    String? id,
    String? userId,
    String? businessName,
    String? specialization,
    double? latitude,
    double? longitude,
    double? rating,
    int? completedJobs,
    bool? isAvailable,
    String? phoneNumber,
    List<String>? services,
  }) {
    return ServiceProvider(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      specialization: specialization ?? this.specialization,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      completedJobs: completedJobs ?? this.completedJobs,
      isAvailable: isAvailable ?? this.isAvailable,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      services: services ?? this.services,
    );
  }

  /// Calculate approximate distance (in km) from a given point.
  double distanceFrom(double lat, double lng) {
    // Simplified Haversine approximation
    const double earthRadius = 6371.0;
    final dLat = _toRad(lat - latitude);
    final dLng = _toRad(lng - longitude);
    final a = _sin2(dLat / 2) +
        _cos(_toRad(latitude)) * _cos(_toRad(lat)) * _sin2(dLng / 2);
    return earthRadius * 2 * _atan2(_sqrt(a), _sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * 3.14159265359 / 180;
  static double _sin2(double x) {
    final s = _sin(x);
    return s * s;
  }

  // Using dart:math would be cleaner but keeping dependency-free for model
  static double _sin(double x) {
    // Taylor approximation (good enough for distance calc)
    x = x % (2 * 3.14159265359);
    double result = 0, term = x;
    for (int i = 1; i <= 10; i++) {
      result += term;
      term *= -x * x / ((2 * i) * (2 * i + 1));
    }
    return result;
  }

  static double _cos(double x) => _sin(x + 3.14159265359 / 2);
  static double _sqrt(double x) {
    if (x <= 0) return 0;
    double g = x;
    for (int i = 0; i < 20; i++) {
      g = (g + x / g) / 2;
    }
    return g;
  }

  static double _atan2(double y, double x) {
    if (x > 0) return _atan(y / x);
    if (x < 0 && y >= 0) return _atan(y / x) + 3.14159265359;
    if (x < 0 && y < 0) return _atan(y / x) - 3.14159265359;
    if (y > 0) return 3.14159265359 / 2;
    if (y < 0) return -3.14159265359 / 2;
    return 0;
  }

  static double _atan(double x) {
    double result = 0, term = x;
    for (int i = 0; i < 20; i++) {
      result += term / (2 * i + 1) * (i % 2 == 0 ? 1 : -1);
      term *= x * x;
    }
    return result;
  }
}
