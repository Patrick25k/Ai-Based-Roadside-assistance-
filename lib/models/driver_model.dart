import 'user_model.dart';

/// Driver-specific data model extending AppUser functionality.
class Driver extends AppUser {
  /// Vehicle make / brand (e.g. Toyota, Honda).
  final String vehicleType;
  /// Body style (e.g. Sedan, SUV).
  final String vehicleBodyType;
  final String licensePlateNumber;
  final String? vehicleModel;
  final String? vehicleColor;
  final String? registrationNumber;
  final int? yearOfManufacture;
  final List<String> diagnosisHistory;
  final int totalRequests;
  final double averageRating;

  const Driver({
    required String uid,
    required String email,
    required String displayName,
    required String phoneNumber,
    required this.vehicleType,
    this.vehicleBodyType = '',
    required this.licensePlateNumber,
    this.vehicleModel,
    this.vehicleColor,
    this.registrationNumber,
    this.yearOfManufacture,
    this.diagnosisHistory = const [],
    this.totalRequests = 0,
    this.averageRating = 0.0,
    String? profileImageUrl,
    double? latitude,
    double? longitude,
    bool isAvailable = true,
    required DateTime createdAt,
  }) : super(
    uid: uid,
    email: email,
    displayName: displayName,
    phoneNumber: phoneNumber,
    role: UserRole.driver,
    profileImageUrl: profileImageUrl,
    latitude: latitude,
    longitude: longitude,
    isAvailable: isAvailable,
    createdAt: createdAt,
  );

  /// Create from Firestore document.
  factory Driver.fromMap(Map<String, dynamic> map, String uid) {
    return Driver(
      uid: uid,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      vehicleType: map['vehicleType'] ?? '',
      vehicleBodyType: map['vehicleBodyType'] as String? ?? '',
      licensePlateNumber: map['licensePlateNumber'] ?? '',
      vehicleModel: map['vehicleModel'],
      vehicleColor: map['vehicleColor'],
      registrationNumber: map['registrationNumber'],
      yearOfManufacture: map['yearOfManufacture'],
      diagnosisHistory: List<String>.from(map['diagnosisHistory'] ?? []),
      totalRequests: map['totalRequests'] ?? 0,
      averageRating: (map['averageRating'] as num?)?.toDouble() ?? 0.0,
      profileImageUrl: map['profileImageUrl'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isAvailable: map['isAvailable'] ?? true,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  /// Convert to Firestore-compatible map.
  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    baseMap.addAll({
      'vehicleType': vehicleType,
      'vehicleBodyType': vehicleBodyType,
      'licensePlateNumber': licensePlateNumber,
      'vehicleModel': vehicleModel,
      'vehicleColor': vehicleColor,
      'registrationNumber': registrationNumber,
      'yearOfManufacture': yearOfManufacture,
      'diagnosisHistory': diagnosisHistory,
      'totalRequests': totalRequests,
      'averageRating': averageRating,
    });
    return baseMap;
  }

  /// Create a copy with updated driver-specific fields.
  Driver copyAsDriver({
    String? vehicleType,
    String? vehicleBodyType,
    String? licensePlateNumber,
    String? vehicleModel,
    String? vehicleColor,
    String? registrationNumber,
    int? yearOfManufacture,
    List<String>? diagnosisHistory,
    int? totalRequests,
    double? averageRating,
  }) {
    return Driver(
      uid: uid,
      email: email,
      displayName: displayName,
      phoneNumber: phoneNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleBodyType: vehicleBodyType ?? this.vehicleBodyType,
      licensePlateNumber: licensePlateNumber ?? this.licensePlateNumber,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      yearOfManufacture: yearOfManufacture ?? this.yearOfManufacture,
      diagnosisHistory: diagnosisHistory ?? this.diagnosisHistory,
      totalRequests: totalRequests ?? this.totalRequests,
      averageRating: averageRating ?? this.averageRating,
      profileImageUrl: profileImageUrl,
      latitude: latitude,
      longitude: longitude,
      isAvailable: isAvailable,
      createdAt: createdAt,
    );
  }
}
