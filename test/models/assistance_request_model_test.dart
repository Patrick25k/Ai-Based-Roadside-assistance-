import 'package:flutter_test/flutter_test.dart';
import 'package:roadside_assist/models/assistance_request_model.dart';

void main() {
  group('AssistanceRequest Model', () {
    final now = DateTime(2025, 6, 15, 10, 30);

    final testRequest = AssistanceRequest(
      id: 'req-001',
      driverId: 'driver-001',
      mechanicId: 'mech-001',
      diagnosisId: 'diag-001',
      description: 'Engine won\'t start — battery failure',
      latitude: -1.2921,
      longitude: 36.8219,
      locationDescription: 'Nairobi CBD, near Kenyatta Avenue',
      status: RequestStatus.pending,
      createdAt: now,
      isSmsRequest: false,
    );

    test('toMap produces correct map', () {
      final map = testRequest.toMap();

      expect(map['driverId'], 'driver-001');
      expect(map['mechanicId'], 'mech-001');
      expect(map['diagnosisId'], 'diag-001');
      expect(map['latitude'], -1.2921);
      expect(map['longitude'], 36.8219);
      expect(map['status'], 'pending');
      expect(map['isSmsRequest'], false);
    });

    test('fromMap creates correct AssistanceRequest', () {
      final map = testRequest.toMap();
      final restored = AssistanceRequest.fromMap(map, 'req-001');

      expect(restored.id, 'req-001');
      expect(restored.driverId, 'driver-001');
      expect(restored.mechanicId, 'mech-001');
      expect(restored.status, RequestStatus.pending);
    });

    test('fromMap handles missing optional fields', () {
      final map = {
        'driverId': 'd1',
        'description': 'Help!',
        'latitude': 0.0,
        'longitude': 0.0,
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      };
      final request = AssistanceRequest.fromMap(map, 'req-2');

      expect(request.mechanicId, isNull);
      expect(request.diagnosisId, isNull);
      expect(request.acceptedAt, isNull);
      expect(request.completedAt, isNull);
      expect(request.isSmsRequest, false);
    });
  });

  group('RequestStatus', () {
    test('all status labels are correct', () {
      final pending = AssistanceRequest(
        id: '1', driverId: 'd', description: '', latitude: 0, longitude: 0,
        status: RequestStatus.pending, createdAt: DateTime.now(),
      );
      expect(pending.statusLabel, '⏳ Pending');

      final accepted = AssistanceRequest(
        id: '2', driverId: 'd', description: '', latitude: 0, longitude: 0,
        status: RequestStatus.accepted, createdAt: DateTime.now(),
      );
      expect(accepted.statusLabel, '✅ Accepted');

      final inProgress = AssistanceRequest(
        id: '3', driverId: 'd', description: '', latitude: 0, longitude: 0,
        status: RequestStatus.inProgress, createdAt: DateTime.now(),
      );
      expect(inProgress.statusLabel, '🔧 In Progress');

      final completed = AssistanceRequest(
        id: '4', driverId: 'd', description: '', latitude: 0, longitude: 0,
        status: RequestStatus.completed, createdAt: DateTime.now(),
      );
      expect(completed.statusLabel, '✔️ Completed');

      final cancelled = AssistanceRequest(
        id: '5', driverId: 'd', description: '', latitude: 0, longitude: 0,
        status: RequestStatus.cancelled, createdAt: DateTime.now(),
      );
      expect(cancelled.statusLabel, '❌ Cancelled');
    });
  });

  group('RequestStatus serialization', () {
    test('all statuses serialize correctly', () {
      for (final status in RequestStatus.values) {
        final request = AssistanceRequest(
          id: 'r', driverId: 'd', description: '', latitude: 0, longitude: 0,
          status: status, createdAt: DateTime.now(),
        );
        final map = request.toMap();
        final restored = AssistanceRequest.fromMap(map, 'r');
        expect(restored.status, status);
      }
    });
  });
}
