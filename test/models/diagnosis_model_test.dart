import 'package:flutter_test/flutter_test.dart';
import 'package:roadside_assist/models/diagnosis_model.dart';

void main() {
  group('Diagnosis Model', () {
    final now = DateTime(2025, 6, 15, 10, 30);

    final testDiagnosis = Diagnosis(
      id: 'diag-001',
      vehicleId: 'vehicle-001',
      driverId: 'driver-001',
      symptoms: ['Engine stalls', 'Rough idling'],
      predictedIssue: 'Engine Performance Issue',
      confidenceScore: 0.87,
      severity: DiagnosisSeverity.high,
      recommendation: 'Check spark plugs and air filter.',
      createdAt: now,
      isOfflineDiagnosis: true,
    );

    test('toMap produces correct map', () {
      final map = testDiagnosis.toMap();

      expect(map['vehicleId'], 'vehicle-001');
      expect(map['driverId'], 'driver-001');
      expect(map['symptoms'], ['Engine stalls', 'Rough idling']);
      expect(map['predictedIssue'], 'Engine Performance Issue');
      expect(map['confidenceScore'], 0.87);
      expect(map['severity'], 'high');
      expect(map['recommendation'], 'Check spark plugs and air filter.');
      expect(map['isOfflineDiagnosis'], true);
    });

    test('fromMap creates correct Diagnosis', () {
      final map = testDiagnosis.toMap();
      final restored = Diagnosis.fromMap(map, 'diag-001');

      expect(restored.id, 'diag-001');
      expect(restored.vehicleId, 'vehicle-001');
      expect(restored.driverId, 'driver-001');
      expect(restored.symptoms, ['Engine stalls', 'Rough idling']);
      expect(restored.predictedIssue, 'Engine Performance Issue');
      expect(restored.confidenceScore, 0.87);
      expect(restored.severity, DiagnosisSeverity.high);
      expect(restored.isOfflineDiagnosis, true);
    });

    test('fromMap handles missing fields gracefully', () {
      final restored = Diagnosis.fromMap({}, 'diag-empty');

      expect(restored.id, 'diag-empty');
      expect(restored.vehicleId, '');
      expect(restored.driverId, '');
      expect(restored.symptoms, isEmpty);
      expect(restored.predictedIssue, '');
      expect(restored.confidenceScore, 0.0);
      expect(restored.severity, DiagnosisSeverity.medium); // default
    });
  });

  group('DiagnosisSeverity', () {
    test('severityLabel returns correct emoji labels', () {
      final low = Diagnosis(
        id: '1', vehicleId: 'v', driverId: 'd', symptoms: [],
        predictedIssue: '', confidenceScore: 0, severity: DiagnosisSeverity.low,
        recommendation: '', createdAt: DateTime.now(),
      );
      expect(low.severityLabel, '🟢 Low');

      final medium = Diagnosis(
        id: '2', vehicleId: 'v', driverId: 'd', symptoms: [],
        predictedIssue: '', confidenceScore: 0, severity: DiagnosisSeverity.medium,
        recommendation: '', createdAt: DateTime.now(),
      );
      expect(medium.severityLabel, '🟡 Medium');

      final high = Diagnosis(
        id: '3', vehicleId: 'v', driverId: 'd', symptoms: [],
        predictedIssue: '', confidenceScore: 0, severity: DiagnosisSeverity.high,
        recommendation: '', createdAt: DateTime.now(),
      );
      expect(high.severityLabel, '🟠 High');

      final critical = Diagnosis(
        id: '4', vehicleId: 'v', driverId: 'd', symptoms: [],
        predictedIssue: '', confidenceScore: 0, severity: DiagnosisSeverity.critical,
        recommendation: '', createdAt: DateTime.now(),
      );
      expect(critical.severityLabel, '🔴 Critical');
    });
  });
}
