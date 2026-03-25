import 'package:flutter_test/flutter_test.dart';
import 'package:roadside_assist/models/vehicle_model.dart';

void main() {
  group('Vehicle Model', () {
    final testVehicle = Vehicle(
      id: 'veh-001',
      ownerId: 'driver-001',
      make: VehicleMake.toyota,
      model: VehicleModel.corolla,
      year: 2022,
      licensePlate: 'KAA 123A',
      mileage: 45000,
    );

    test('toMap produces correct map', () {
      final map = testVehicle.toMap();

      expect(map['ownerId'], 'driver-001');
      expect(map['make'], 'toyota');
      expect(map['model'], 'corolla');
      expect(map['year'], 2022);
      expect(map['licensePlate'], 'KAA 123A');
      expect(map['mileage'], 45000);
    });

    test('fromMap creates correct Vehicle', () {
      final map = testVehicle.toMap();
      final restored = Vehicle.fromMap(map, 'veh-001');

      expect(restored.id, 'veh-001');
      expect(restored.ownerId, 'driver-001');
      expect(restored.make, VehicleMake.toyota);
      expect(restored.model, VehicleModel.corolla);
      expect(restored.year, 2022);
      expect(restored.licensePlate, 'KAA 123A');
      expect(restored.mileage, 45000);
    });

    test('fromMap handles missing optional fields', () {
      final map = {
        'ownerId': 'owner-1',
        'make': 'toyota',
        'model': 'rav4',
        'year': 2020,
      };
      final vehicle = Vehicle.fromMap(map, 'v1');

      expect(vehicle.id, 'v1');
      expect(vehicle.licensePlate, isNull);
      expect(vehicle.mileage, isNull);
    });

    test('fromMap uses defaults for missing required fields', () {
      final vehicle = Vehicle.fromMap({}, 'v-empty');

      expect(vehicle.ownerId, '');
      expect(vehicle.make, VehicleMake.toyota); // default
      expect(vehicle.model, VehicleModel.corolla); // default
      expect(vehicle.year, 2020); // default
    });
  });

  group('Vehicle displayName', () {
    test('Corolla display name is correct', () {
      final vehicle = Vehicle(
        id: 'v1', ownerId: 'o1',
        make: VehicleMake.toyota, model: VehicleModel.corolla,
        year: 2023,
      );
      expect(vehicle.displayName, 'Toyota Corolla (2023)');
    });

    test('RAV4 display name is correct', () {
      final vehicle = Vehicle(
        id: 'v2', ownerId: 'o1',
        make: VehicleMake.toyota, model: VehicleModel.rav4,
        year: 2021,
      );
      expect(vehicle.displayName, 'Toyota RAV4 (2021)');
    });
  });
}
