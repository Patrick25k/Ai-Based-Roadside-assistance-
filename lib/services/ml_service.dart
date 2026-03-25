import 'dart:math';
import '../models/diagnosis_model.dart';

/// AI Diagnostic Service — performs on-device vehicle symptom analysis.
///
/// In production, this loads a TFLite model for inference.
/// Currently uses a rule-based engine that mirrors the Random Forest
/// decision logic as a placeholder until the TFLite model is integrated.
class MLService {
  bool _isModelLoaded = false;

  /// Available symptoms for the diagnostic questionnaire.
  static const List<String> availableSymptoms = [
    'Engine won\'t start',
    'Engine stalls',
    'Unusual engine noise',
    'Engine overheating',
    'Check engine light on',
    'Poor acceleration',
    'Rough idling',
    'Excessive exhaust smoke',
    'Oil leak visible',
    'Coolant leak visible',
    'Battery warning light',
    'Dim headlights',
    'Electrical failures',
    'Brake noise (squealing/grinding)',
    'Soft brake pedal',
    'Vibration when braking',
    'Steering wheel vibration',
    'Car pulls to one side',
    'Tire pressure warning',
    'Flat tire',
    'Transmission slipping',
    'Difficulty shifting gears',
    'Strange smell (burning/fuel)',
    'AC not working',
    'Window/lock malfunction',
  ];

  /// Possible diagnostic outcomes.
  static const Map<String, Map<String, dynamic>> _diagnosticRules = {
    'Battery Failure': {
      'symptoms': [
        'Engine won\'t start',
        'Battery warning light',
        'Dim headlights',
        'Electrical failures',
      ],
      'severity': DiagnosisSeverity.high,
      'recommendation':
          'Check battery voltage and connections. Replace battery if voltage is below 12.4V. Inspect alternator output.',
    },
    'Engine Overheating': {
      'symptoms': [
        'Engine overheating',
        'Coolant leak visible',
        'Check engine light on',
        'Strange smell (burning/fuel)',
      ],
      'severity': DiagnosisSeverity.critical,
      'recommendation':
          'Stop driving immediately. Allow engine to cool. Check coolant level and look for leaks. Do not open radiator cap when hot.',
    },
    'Brake System Issue': {
      'symptoms': [
        'Brake noise (squealing/grinding)',
        'Soft brake pedal',
        'Vibration when braking',
        'Car pulls to one side',
      ],
      'severity': DiagnosisSeverity.critical,
      'recommendation':
          'Brake issues are safety-critical. Inspect brake pads, rotors, and brake fluid level. Do not drive if brakes feel unresponsive.',
    },
    'Transmission Problem': {
      'symptoms': [
        'Transmission slipping',
        'Difficulty shifting gears',
        'Unusual engine noise',
        'Poor acceleration',
      ],
      'severity': DiagnosisSeverity.high,
      'recommendation':
          'Check transmission fluid level and condition. Look for leaks under the vehicle. Avoid aggressive driving until inspected.',
    },
    'Tire/Suspension Issue': {
      'symptoms': [
        'Steering wheel vibration',
        'Car pulls to one side',
        'Tire pressure warning',
        'Flat tire',
      ],
      'severity': DiagnosisSeverity.medium,
      'recommendation':
          'Inspect tires for damage and proper inflation. Check wheel alignment. If flat, use spare tire or call for roadside assistance.',
    },
    'Electrical System Fault': {
      'symptoms': [
        'Electrical failures',
        'Window/lock malfunction',
        'Dim headlights',
        'Battery warning light',
      ],
      'severity': DiagnosisSeverity.medium,
      'recommendation':
          'Check fuses and electrical connections. Inspect alternator belt. Have the electrical system diagnosed with an OBD-II scanner.',
    },
    'Engine Performance Issue': {
      'symptoms': [
        'Engine stalls',
        'Rough idling',
        'Poor acceleration',
        'Check engine light on',
        'Excessive exhaust smoke',
      ],
      'severity': DiagnosisSeverity.high,
      'recommendation':
          'Check air filter, spark plugs, and fuel system. An OBD-II scan can reveal specific error codes for targeted repair.',
    },
    'Oil System Problem': {
      'symptoms': [
        'Oil leak visible',
        'Unusual engine noise',
        'Check engine light on',
        'Strange smell (burning/fuel)',
      ],
      'severity': DiagnosisSeverity.high,
      'recommendation':
          'Check oil level immediately. Look for leaks under the vehicle. Do not drive if oil level is critically low — engine damage may occur.',
    },
    'HVAC/Comfort System': {
      'symptoms': ['AC not working', 'Electrical failures'],
      'severity': DiagnosisSeverity.low,
      'recommendation':
          'Check AC refrigerant level and compressor operation. Inspect cabin air filter. This is not safety-critical but affects comfort.',
    },
  };

  /// Initialize the ML service (load model in production).
  Future<void> initialize() async {
    // In production: load TFLite model from assets
    // final interpreter = await Interpreter.fromAsset('vehicle_diagnostic_model.tflite');
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate load
    _isModelLoaded = true;
  }

  /// Whether the model/engine is ready for inference.
  bool get isReady => _isModelLoaded;

  /// Run diagnostic inference on the given symptoms.
  ///
  /// Returns a [Diagnosis] with the predicted issue, confidence, and recommendation.
  Diagnosis runDiagnosis({
    required List<String> symptoms,
    required String vehicleId,
    required String driverId,
  }) {
    if (symptoms.isEmpty) {
      return Diagnosis(
        id: '',
        vehicleId: vehicleId,
        driverId: driverId,
        symptoms: symptoms,
        predictedIssue: 'No symptoms provided',
        confidenceScore: 0.0,
        severity: DiagnosisSeverity.low,
        recommendation: 'Please select at least one symptom to diagnose.',
        createdAt: DateTime.now(),
        isOfflineDiagnosis: true,
      );
    }

    // Score each possible diagnosis based on symptom overlap
    String bestMatch = 'General Inspection Needed';
    double bestScore = 0.0;
    DiagnosisSeverity bestSeverity = DiagnosisSeverity.low;
    String bestRecommendation =
        'No specific issue identified. A general inspection by a qualified mechanic is recommended.';

    _diagnosticRules.forEach((issue, data) {
      final ruleSymptoms = data['symptoms'] as List<String>;
      final matchCount =
          symptoms.where((s) => ruleSymptoms.contains(s)).length;
      final score = matchCount / ruleSymptoms.length;

      if (score > bestScore) {
        bestScore = score;
        bestMatch = issue;
        bestSeverity = data['severity'] as DiagnosisSeverity;
        bestRecommendation = data['recommendation'] as String;
      }
    });

    // Add some variance to simulate ML confidence
    final random = Random();
    final confidence =
        (bestScore * 0.7 + 0.2 + random.nextDouble() * 0.1).clamp(0.0, 1.0);

    return Diagnosis(
      id: '',
      vehicleId: vehicleId,
      driverId: driverId,
      symptoms: symptoms,
      predictedIssue: bestMatch,
      confidenceScore: confidence,
      severity: bestSeverity,
      recommendation: bestRecommendation,
      createdAt: DateTime.now(),
      isOfflineDiagnosis: true,
    );
  }

  /// Async wrapper for diagnosis (for Future-based calls).
  Future<Diagnosis> diagnose({
    required String driverId,
    required String vehicleId,
    required List<String> symptoms,
  }) async {
    return runDiagnosis(
      symptoms: symptoms,
      vehicleId: vehicleId,
      driverId: driverId,
    );
  }
}
