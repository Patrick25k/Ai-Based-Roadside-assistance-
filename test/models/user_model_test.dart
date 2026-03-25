import 'package:flutter_test/flutter_test.dart';
import 'package:roadside_assist/models/user_model.dart';

void main() {
  group('AppUser Model', () {
    final now = DateTime(2025, 3, 20, 14, 30);

    final testUser = AppUser(
      uid: 'user-001',
      email: 'driver@test.com',
      displayName: 'John Doe',
      phoneNumber: '+254712345678',
      role: UserRole.driver,
      latitude: -1.2921,
      longitude: 36.8219,
      isAvailable: true,
      createdAt: now,
    );

    test('toMap produces correct map', () {
      final map = testUser.toMap();

      expect(map['email'], 'driver@test.com');
      expect(map['displayName'], 'John Doe');
      expect(map['phoneNumber'], '+254712345678');
      expect(map['role'], 'driver');
      expect(map['latitude'], -1.2921);
      expect(map['longitude'], 36.8219);
      expect(map['isAvailable'], true);
    });

    test('fromMap creates correct AppUser', () {
      final map = testUser.toMap();
      final restored = AppUser.fromMap(map, 'user-001');

      expect(restored.uid, 'user-001');
      expect(restored.email, 'driver@test.com');
      expect(restored.displayName, 'John Doe');
      expect(restored.phoneNumber, '+254712345678');
      expect(restored.role, UserRole.driver);
      expect(restored.latitude, -1.2921);
      expect(restored.longitude, 36.8219);
      expect(restored.isAvailable, true);
    });

    test('fromMap handles missing fields gracefully', () {
      final restored = AppUser.fromMap({}, 'user-empty');

      expect(restored.uid, 'user-empty');
      expect(restored.email, '');
      expect(restored.displayName, '');
      expect(restored.phoneNumber, '');
      expect(restored.role, UserRole.driver); // default
      expect(restored.isAvailable, true); // default
    });
  });

  group('UserRole Serialization', () {
    test('driver role serializes to "driver"', () {
      final user = AppUser(
        uid: '1', email: 'a@b.com', displayName: 'A',
        phoneNumber: '123', role: UserRole.driver, createdAt: DateTime.now(),
      );
      expect(user.toMap()['role'], 'driver');
    });

    test('mechanic role serializes to "mechanic"', () {
      final user = AppUser(
        uid: '2', email: 'b@b.com', displayName: 'B',
        phoneNumber: '456', role: UserRole.mechanic, createdAt: DateTime.now(),
      );
      expect(user.toMap()['role'], 'mechanic');
    });

    test('admin role serializes to "admin"', () {
      final user = AppUser(
        uid: '3', email: 'c@b.com', displayName: 'C',
        phoneNumber: '789', role: UserRole.admin, createdAt: DateTime.now(),
      );
      expect(user.toMap()['role'], 'admin');
    });

    test('fromMap correctly parses mechanic role', () {
      final user = AppUser.fromMap({'role': 'mechanic'}, 'uid');
      expect(user.role, UserRole.mechanic);
    });

    test('fromMap correctly parses admin role', () {
      final user = AppUser.fromMap({'role': 'admin'}, 'uid');
      expect(user.role, UserRole.admin);
    });
  });

  group('AppUser.copyWith', () {
    test('copies with modified fields', () {
      final original = AppUser(
        uid: 'u1', email: 'test@test.com', displayName: 'Original',
        phoneNumber: '111', role: UserRole.driver, createdAt: DateTime.now(),
        isAvailable: false, latitude: 0.0, longitude: 0.0,
      );

      final updated = original.copyWith(
        displayName: 'Updated',
        isAvailable: true,
        latitude: 1.5,
        longitude: 2.5,
      );

      expect(updated.uid, 'u1'); // unchanged
      expect(updated.email, 'test@test.com'); // unchanged
      expect(updated.displayName, 'Updated'); // changed
      expect(updated.isAvailable, true); // changed
      expect(updated.latitude, 1.5); // changed
      expect(updated.longitude, 2.5); // changed
    });
  });
}
