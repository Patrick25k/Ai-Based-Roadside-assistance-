/// Status of an assistance request.
enum RequestStatus { pending, accepted, inProgress, completed, cancelled }

/// Represents a roadside assistance request from a driver.
class AssistanceRequest {
  final String id;
  final String driverId;
  final String? mechanicId;
  final String? diagnosisId;
  final String description;
  final double latitude;
  final double longitude;
  final String locationDescription;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? completedAt;
  final bool isSmsRequest;

  const AssistanceRequest({
    required this.id,
    required this.driverId,
    this.mechanicId,
    this.diagnosisId,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.locationDescription = '',
    this.status = RequestStatus.pending,
    required this.createdAt,
    this.acceptedAt,
    this.completedAt,
    this.isSmsRequest = false,
  });

  factory AssistanceRequest.fromMap(Map<String, dynamic> map, String id) {
    return AssistanceRequest(
      id: id,
      driverId: map['driverId'] ?? '',
      mechanicId: map['mechanicId'],
      diagnosisId: map['diagnosisId'],
      description: map['description'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      locationDescription: map['locationDescription'] ?? '',
      status: RequestStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => RequestStatus.pending,
      ),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      acceptedAt: map['acceptedAt'] != null
          ? DateTime.tryParse(map['acceptedAt'])
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.tryParse(map['completedAt'])
          : null,
      isSmsRequest: map['isSmsRequest'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'driverId': driverId,
      'mechanicId': mechanicId,
      'diagnosisId': diagnosisId,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'locationDescription': locationDescription,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'acceptedAt': acceptedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'isSmsRequest': isSmsRequest,
    };
  }

  /// Status display label with icon.
  String get statusLabel {
    switch (status) {
      case RequestStatus.pending:
        return '⏳ Pending';
      case RequestStatus.accepted:
        return '✅ Accepted';
      case RequestStatus.inProgress:
        return '🔧 In Progress';
      case RequestStatus.completed:
        return '✔️ Completed';
      case RequestStatus.cancelled:
        return '❌ Cancelled';
    }
  }

  /// Create a copy with modified fields.
  AssistanceRequest copyWith({
    String? id,
    String? driverId,
    String? mechanicId,
    String? diagnosisId,
    String? description,
    double? latitude,
    double? longitude,
    String? locationDescription,
    RequestStatus? status,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? completedAt,
    bool? isSmsRequest,
  }) {
    return AssistanceRequest(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      mechanicId: mechanicId ?? this.mechanicId,
      diagnosisId: diagnosisId ?? this.diagnosisId,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationDescription: locationDescription ?? this.locationDescription,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      completedAt: completedAt ?? this.completedAt,
      isSmsRequest: isSmsRequest ?? this.isSmsRequest,
    );
  }
}
