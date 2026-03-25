/// Supported vehicle makes for the pilot program.
enum VehicleMake { toyota }

/// Supported vehicle models for the pilot.
enum VehicleModel { corolla, rav4 }

/// Represents a vehicle registered by a driver.
class Vehicle {
  final String id;
  final String ownerId;
  final VehicleMake make;
  final VehicleModel model;
  final int year;
  final String? licensePlate;
  final int? mileage;

  const Vehicle({
    required this.id,
    required this.ownerId,
    required this.make,
    required this.model,
    required this.year,
    this.licensePlate,
    this.mileage,
  });

  /// Human-readable name.
  String get displayName =>
      'Toyota ${model == VehicleModel.corolla ? 'Corolla' : 'RAV4'} ($year)';

  factory Vehicle.fromMap(Map<String, dynamic> map, String id) {
    return Vehicle(
      id: id,
      ownerId: map['ownerId'] ?? '',
      make: VehicleMake.values.firstWhere(
        (m) => m.name == map['make'],
        orElse: () => VehicleMake.toyota,
      ),
      model: VehicleModel.values.firstWhere(
        (m) => m.name == map['model'],
        orElse: () => VehicleModel.corolla,
      ),
      year: map['year'] ?? 2020,
      licensePlate: map['licensePlate'],
      mileage: map['mileage'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'make': make.name,
      'model': model.name,
      'year': year,
      'licensePlate': licensePlate,
      'mileage': mileage,
    };
  }

  /// Create a copy with modified fields.
  Vehicle copyWith({
    String? id,
    String? ownerId,
    VehicleMake? make,
    VehicleModel? model,
    int? year,
    String? licensePlate,
    int? mileage,
  }) {
    return Vehicle(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      licensePlate: licensePlate ?? this.licensePlate,
      mileage: mileage ?? this.mileage,
    );
  }
}
