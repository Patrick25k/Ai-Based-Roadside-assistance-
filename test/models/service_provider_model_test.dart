import 'package:flutter_test/flutter_test.dart';
import 'package:roadside_assist/models/service_provider_model.dart';

void main() {
  group('ServiceProvider Model', () {
    final testProvider = ServiceProvider(
      id: 'sp-001',
      userId: 'user-001',
      businessName: 'Nairobi Auto Care',
      specialization: 'Engine Repair',
      latitude: -1.2864,
      longitude: 36.8172,
      rating: 4.5,
      completedJobs: 120,
      isAvailable: true,
      phoneNumber: '+254712000001',
      services: ['Engine Repair', 'Brake Service', 'Battery Replacement'],
    );

    test('toMap produces correct map', () {
      final map = testProvider.toMap();

      expect(map['userId'], 'user-001');
      expect(map['businessName'], 'Nairobi Auto Care');
      expect(map['specialization'], 'Engine Repair');
      expect(map['latitude'], -1.2864);
      expect(map['longitude'], 36.8172);
      expect(map['rating'], 4.5);
      expect(map['completedJobs'], 120);
      expect(map['isAvailable'], true);
      expect(map['phoneNumber'], '+254712000001');
      expect(map['services'], hasLength(3));
    });

    test('fromMap creates correct ServiceProvider', () {
      final map = testProvider.toMap();
      final restored = ServiceProvider.fromMap(map, 'sp-001');

      expect(restored.id, 'sp-001');
      expect(restored.userId, 'user-001');
      expect(restored.businessName, 'Nairobi Auto Care');
      expect(restored.rating, 4.5);
      expect(restored.completedJobs, 120);
      expect(restored.services, ['Engine Repair', 'Brake Service', 'Battery Replacement']);
    });

    test('fromMap handles missing fields gracefully', () {
      final restored = ServiceProvider.fromMap({}, 'sp-empty');

      expect(restored.id, 'sp-empty');
      expect(restored.userId, '');
      expect(restored.businessName, '');
      expect(restored.latitude, 0.0);
      expect(restored.longitude, 0.0);
      expect(restored.rating, 0.0);
      expect(restored.completedJobs, 0);
      expect(restored.isAvailable, true); // default
      expect(restored.services, isEmpty);
    });
  });

  group('ServiceProvider.distanceFrom', () {
    test('distance from same point is approximately 0', () {
      final provider = ServiceProvider(
        id: 'p1', userId: 'u1', businessName: 'Test',
        specialization: 'General', latitude: -1.2864, longitude: 36.8172,
        phoneNumber: '123',
      );

      final dist = provider.distanceFrom(-1.2864, 36.8172);
      expect(dist, closeTo(0.0, 0.01));
    });

    test('distance between Nairobi points is reasonable', () {
      // Nairobi CBD to Westlands (~5 km)
      final provider = ServiceProvider(
        id: 'p1', userId: 'u1', businessName: 'CBD Shop',
        specialization: 'General', latitude: -1.2864, longitude: 36.8172,
        phoneNumber: '123',
      );

      // Westlands approx coordinates
      final dist = provider.distanceFrom(-1.2635, 36.8033);
      expect(dist, greaterThan(0.5)); // at least 0.5 km
      expect(dist, lessThan(20.0)); // less than 20 km (Taylor-series approx)
    });
  });
}
