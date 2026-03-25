/// Severity level of a diagnosis.
enum DiagnosisSeverity { low, medium, high, critical }

/// Represents an AI-generated vehicle diagnosis result.
class Diagnosis {
  final String id;
  final String vehicleId;
  final String driverId;
  final List<String> symptoms;
  final String predictedIssue;
  final double confidenceScore;
  final DiagnosisSeverity severity;
  final String recommendation;
  final DateTime createdAt;
  final bool isOfflineDiagnosis;

  const Diagnosis({
    required this.id,
    required this.vehicleId,
    required this.driverId,
    required this.symptoms,
    required this.predictedIssue,
    required this.confidenceScore,
    required this.severity,
    required this.recommendation,
    required this.createdAt,
    this.isOfflineDiagnosis = false,
  });

  factory Diagnosis.fromMap(Map<String, dynamic> map, String id) {
    return Diagnosis(
      id: id,
      vehicleId: map['vehicleId'] ?? '',
      driverId: map['driverId'] ?? '',
      symptoms: List<String>.from(map['symptoms'] ?? []),
      predictedIssue: map['predictedIssue'] ?? '',
      confidenceScore: (map['confidenceScore'] as num?)?.toDouble() ?? 0.0,
      severity: DiagnosisSeverity.values.firstWhere(
        (s) => s.name == map['severity'],
        orElse: () => DiagnosisSeverity.medium,
      ),
      recommendation: map['recommendation'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      isOfflineDiagnosis: map['isOfflineDiagnosis'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'driverId': driverId,
      'symptoms': symptoms,
      'predictedIssue': predictedIssue,
      'confidenceScore': confidenceScore,
      'severity': severity.name,
      'recommendation': recommendation,
      'createdAt': createdAt.toIso8601String(),
      'isOfflineDiagnosis': isOfflineDiagnosis,
    };
  }

  /// Color-coded severity.
  String get severityLabel {
    switch (severity) {
      case DiagnosisSeverity.low:
        return '🟢 Low';
      case DiagnosisSeverity.medium:
        return '🟡 Medium';
      case DiagnosisSeverity.high:
        return '🟠 High';
      case DiagnosisSeverity.critical:
        return '🔴 Critical';
    }
  }

  /// Create a copy with modified fields.
  Diagnosis copyWith({
    String? id,
    String? vehicleId,
    String? driverId,
    List<String>? symptoms,
    String? predictedIssue,
    double? confidenceScore,
    DiagnosisSeverity? severity,
    String? recommendation,
    DateTime? createdAt,
    bool? isOfflineDiagnosis,
  }) {
    return Diagnosis(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      driverId: driverId ?? this.driverId,
      symptoms: symptoms ?? this.symptoms,
      predictedIssue: predictedIssue ?? this.predictedIssue,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      severity: severity ?? this.severity,
      recommendation: recommendation ?? this.recommendation,
      createdAt: createdAt ?? this.createdAt,
      isOfflineDiagnosis: isOfflineDiagnosis ?? this.isOfflineDiagnosis,
    );
  }
}
