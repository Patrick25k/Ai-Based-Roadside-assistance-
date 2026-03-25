import 'user_model.dart';

/// Approval status for mechanics.
enum MechanicApprovalStatus { pending, approved, rejected }

/// Mechanic-specific data model with approval workflow.
class Mechanic extends AppUser {
  final String garageName;
  final String specialization; // engine, electrical, tires, brakes, suspension, etc.
  final int yearsOfExperience;
  final String rdbCertificateUrl;
  final String rdbCertificateName;
  final MechanicApprovalStatus approvalStatus;
  final String? rejectionReason;
  final DateTime? approvedAt;
  final List<String> jobHistory;
  final int totalJobsCompleted;
  final double averageRating;
  final List<String> serviceAreas; // List of regions/areas they serve

  const Mechanic({
    required String uid,
    required String email,
    required String displayName,
    required String phoneNumber,
    required this.garageName,
    required this.specialization,
    required this.yearsOfExperience,
    required this.rdbCertificateUrl,
    required this.rdbCertificateName,
    this.approvalStatus = MechanicApprovalStatus.pending,
    this.rejectionReason,
    this.approvedAt,
    this.jobHistory = const [],
    this.totalJobsCompleted = 0,
    this.averageRating = 0.0,
    this.serviceAreas = const [],
    String? profileImageUrl,
    double? latitude,
    double? longitude,
    bool isAvailable = false, // Mechanics start offline
    required DateTime createdAt,
  }) : super(
    uid: uid,
    email: email,
    displayName: displayName,
    phoneNumber: phoneNumber,
    role: UserRole.mechanic,
    profileImageUrl: profileImageUrl,
    latitude: latitude,
    longitude: longitude,
    isAvailable: isAvailable,
    createdAt: createdAt,
  );

  /// Create from Firestore document.
  factory Mechanic.fromMap(Map<String, dynamic> map, String uid) {
    return Mechanic(
      uid: uid,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      garageName: map['garageName'] ?? '',
      specialization: map['specialization'] ?? '',
      yearsOfExperience: map['yearsOfExperience'] ?? 0,
      rdbCertificateUrl: map['rdbCertificateUrl'] ?? '',
      rdbCertificateName: map['rdbCertificateName'] ?? '',
      approvalStatus: MechanicApprovalStatus.values.firstWhere(
        (s) => s.name == map['approvalStatus'],
        orElse: () => MechanicApprovalStatus.pending,
      ),
      rejectionReason: map['rejectionReason'],
      approvedAt: map['approvedAt'] != null
          ? DateTime.tryParse(map['approvedAt'])
          : null,
      jobHistory: List<String>.from(map['jobHistory'] ?? []),
      totalJobsCompleted: map['totalJobsCompleted'] ?? 0,
      averageRating: (map['averageRating'] as num?)?.toDouble() ?? 0.0,
      serviceAreas: List<String>.from(map['serviceAreas'] ?? []),
      profileImageUrl: map['profileImageUrl'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isAvailable: map['isAvailable'] ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  /// Convert to Firestore-compatible map.
  @override
  Map<String, dynamic> toMap() {
    final baseMap = super.toMap();
    baseMap.addAll({
      'garageName': garageName,
      'specialization': specialization,
      'yearsOfExperience': yearsOfExperience,
      'rdbCertificateUrl': rdbCertificateUrl,
      'rdbCertificateName': rdbCertificateName,
      'approvalStatus': approvalStatus.name,
      'rejectionReason': rejectionReason,
      'approvedAt': approvedAt?.toIso8601String(),
      'jobHistory': jobHistory,
      'totalJobsCompleted': totalJobsCompleted,
      'averageRating': averageRating,
      'serviceAreas': serviceAreas,
    });
    return baseMap;
  }

  /// Check if mechanic can login (must be approved).
  bool get canLogin => approvalStatus == MechanicApprovalStatus.approved;

  /// Create a copy with updated mechanic-specific fields.
  Mechanic copyAsMechanic({
    String? garageName,
    String? specialization,
    int? yearsOfExperience,
    String? rdbCertificateUrl,
    String? rdbCertificateName,
    MechanicApprovalStatus? approvalStatus,
    String? rejectionReason,
    DateTime? approvedAt,
    List<String>? jobHistory,
    int? totalJobsCompleted,
    double? averageRating,
    List<String>? serviceAreas,
    bool? isAvailable,
  }) {
    return Mechanic(
      uid: uid,
      email: email,
      displayName: displayName,
      phoneNumber: phoneNumber,
      garageName: garageName ?? this.garageName,
      specialization: specialization ?? this.specialization,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      rdbCertificateUrl: rdbCertificateUrl ?? this.rdbCertificateUrl,
      rdbCertificateName: rdbCertificateName ?? this.rdbCertificateName,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      approvedAt: approvedAt ?? this.approvedAt,
      jobHistory: jobHistory ?? this.jobHistory,
      totalJobsCompleted: totalJobsCompleted ?? this.totalJobsCompleted,
      averageRating: averageRating ?? this.averageRating,
      serviceAreas: serviceAreas ?? this.serviceAreas,
      profileImageUrl: profileImageUrl,
      latitude: latitude,
      longitude: longitude,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt,
    );
  }
}
