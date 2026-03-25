import 'package:flutter_test/flutter_test.dart';
import 'package:roadside_assist/services/ml_service.dart';
import 'package:roadside_assist/models/diagnosis_model.dart';

void main() {
  late MLService mlService;

  setUp(() async {
    mlService = MLService();
    await mlService.initialize();
  });

  group('MLService Initialization', () {
    test('model should be ready after initialization', () {
      expect(mlService.isReady, isTrue);
    });

    test('available symptoms list should have 25 items', () {
      expect(MLService.availableSymptoms.length, 25);
    });
  });

  group('MLService.runDiagnosis — Empty Input', () {
    test('returns "No symptoms provided" for empty list', () {
      final result = mlService.runDiagnosis(
        symptoms: [],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'No symptoms provided');
      expect(result.confidenceScore, 0.0);
      expect(result.severity, DiagnosisSeverity.low);
    });
  });

  group('MLService.runDiagnosis — Battery Symptoms', () {
    test('battery symptoms predict Battery Failure', () {
      final result = mlService.runDiagnosis(
        symptoms: [
          "Engine won't start",
          'Battery warning light',
          'Dim headlights',
          'Electrical failures',
        ],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'Battery Failure');
      expect(result.severity, DiagnosisSeverity.high);
      expect(result.confidenceScore, greaterThan(0.0));
      expect(result.recommendation, isNotEmpty);
    });
  });

  group('MLService.runDiagnosis — Brake Symptoms', () {
    test('brake symptoms predict Brake System Issue', () {
      final result = mlService.runDiagnosis(
        symptoms: [
          'Brake noise (squealing/grinding)',
          'Soft brake pedal',
          'Vibration when braking',
        ],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'Brake System Issue');
      expect(result.severity, DiagnosisSeverity.critical);
    });
  });

  group('MLService.runDiagnosis — Engine Overheating', () {
    test('overheating symptoms map to critical severity', () {
      final result = mlService.runDiagnosis(
        symptoms: [
          'Engine overheating',
          'Coolant leak visible',
          'Check engine light on',
          'Strange smell (burning/fuel)',
        ],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'Engine Overheating');
      expect(result.severity, DiagnosisSeverity.critical);
    });
  });

  group('MLService.runDiagnosis — Transmission', () {
    test('transmission symptoms predict Transmission Problem', () {
      final result = mlService.runDiagnosis(
        symptoms: [
          'Transmission slipping',
          'Difficulty shifting gears',
        ],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'Transmission Problem');
      expect(result.severity, DiagnosisSeverity.high);
    });
  });

  group('MLService.runDiagnosis — Tire/Suspension', () {
    test('tire symptoms predict Tire/Suspension Issue', () {
      final result = mlService.runDiagnosis(
        symptoms: [
          'Flat tire',
          'Tire pressure warning',
          'Steering wheel vibration',
        ],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'Tire/Suspension Issue');
      expect(result.severity, DiagnosisSeverity.medium);
    });
  });

  group('MLService.runDiagnosis — HVAC', () {
    test('AC symptom predicts HVAC/Comfort System', () {
      final result = mlService.runDiagnosis(
        symptoms: ['AC not working'],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'HVAC/Comfort System');
      expect(result.severity, DiagnosisSeverity.low);
    });
  });

  group('MLService.runDiagnosis — Oil System', () {
    test('oil symptoms predict Oil System Problem', () {
      final result = mlService.runDiagnosis(
        symptoms: [
          'Oil leak visible',
          'Unusual engine noise',
          'Strange smell (burning/fuel)',
        ],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.predictedIssue, 'Oil System Problem');
    });
  });

  group('MLService.runDiagnosis — Output Structure', () {
    test('result has correct vehicleId and driverId', () {
      final result = mlService.runDiagnosis(
        symptoms: ['Engine stalls'],
        vehicleId: 'vehicle-123',
        driverId: 'driver-456',
      );

      expect(result.vehicleId, 'vehicle-123');
      expect(result.driverId, 'driver-456');
      expect(result.symptoms, ['Engine stalls']);
      expect(result.isOfflineDiagnosis, isTrue);
      expect(result.createdAt, isNotNull);
    });

    test('confidence score is between 0 and 1', () {
      final result = mlService.runDiagnosis(
        symptoms: ['Engine stalls', 'Rough idling'],
        vehicleId: 'v1',
        driverId: 'd1',
      );

      expect(result.confidenceScore, greaterThanOrEqualTo(0.0));
      expect(result.confidenceScore, lessThanOrEqualTo(1.0));
    });
  });
}
