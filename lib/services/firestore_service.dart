import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../models/diagnosis_model.dart';
import '../models/service_provider_model.dart';
import '../models/assistance_request_model.dart';
import '../models/driver_model.dart';
import '../models/mechanic_model.dart';
import 'demo_data_service.dart';

/// Firestore data service with demo mode fallback.
///
/// When [DemoDataService.isDemoMode] is true, all operations use the
/// in-memory demo store. Otherwise, delegates to Cloud Firestore.
/// 
/// ✅ Enhanced with Firebase Authentication & Approval Workflows
class FirestoreService {
  final DemoDataService _demo = DemoDataService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool get _isDemoMode => _demo.isDemoMode;

  // ── Collection names ──
  static const String usersCollection = 'users';
  static const String driversCollection = 'drivers';
  static const String mechanicsCollection = 'mechanics';
  static const String approvalQueueCollection = 'approval_queue';
  static const String requestsCollection = 'requests';
  static const String diagnosesCollection = 'diagnoses';
  static const String vehiclesCollection = 'vehicles';

  // ─── AUTHENTICATION & USER MANAGEMENT ────────────────────────────

  /// Get user by ID
  Future<AppUser?> getUser(String userId) async {
    if (_isDemoMode) return null;
    
    try {
      final doc = await _firestore.collection(usersCollection).doc(userId).get();
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      debugPrint('Get user error: $e');
      rethrow;
    }
  }

  /// Get all users (admin only)
  Future<List<AppUser>> fetchAllUsers({UserRole? filterRole}) async {
    if (_isDemoMode) return DemoDataService.allDemoUsers;

    try {
      Query query = _firestore.collection(usersCollection);
      if (filterRole != null) {
        query = query.where('role', isEqualTo: filterRole.name);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('Get all users error: $e');
      rethrow;
    }
  }

  /// Get all drivers (admin/analytics)
  Future<List<Driver>> getAllDrivers() async {
    if (_isDemoMode) return <Driver>[];

    try {
      final snapshot = await _firestore.collection(driversCollection).get();
      final drivers = <Driver>[];

      for (final doc in snapshot.docs) {
        try {
          final driverData =
              Map<String, dynamic>.from(doc.data() as Map<dynamic, dynamic>);
          final userDoc =
              await _firestore.collection(usersCollection).doc(doc.id).get();
          if (userDoc.exists && userDoc.data() != null) {
            final userData =
                Map<String, dynamic>.from(userDoc.data()! as Map);
            drivers.add(Driver.fromMap(
              {...userData, ...driverData},
              doc.id,
            ));
          }
        } catch (_) {
          continue;
        }
      }
      return drivers;
    } catch (e) {
      debugPrint('Get all drivers error: $e');
      rethrow;
    }
  }

  /// Get all mechanics (admin only)
  Future<List<Mechanic>> getAllMechanics({String? filterStatus}) async {
    if (_isDemoMode) return <Mechanic>[];

    try {
      Query query = _firestore.collection(mechanicsCollection);
      if (filterStatus != null) {
        query = query.where('approvalStatus', isEqualTo: filterStatus);
      }

      final snapshot = await query.get();
      final mechanics = <Mechanic>[];

      for (final doc in snapshot.docs) {
        try {
          final mechanicData =
              Map<String, dynamic>.from(doc.data() as Map<dynamic, dynamic>);
          final userDoc =
              await _firestore.collection(usersCollection).doc(doc.id).get();
          if (userDoc.exists && userDoc.data() != null) {
            final userData =
                Map<String, dynamic>.from(userDoc.data()! as Map);
            mechanics.add(Mechanic.fromMap(
              {...userData, ...mechanicData},
              doc.id,
            ));
          }
        } catch (_) {
          continue;
        }
      }
      return mechanics;
    } catch (e) {
      debugPrint('Get all mechanics error: $e');
      rethrow;
    }
  }

  /// Get pending mechanic approval queue
  Future<List<Map<String, dynamic>>> getPendingApprovals() async {
    if (_isDemoMode) return [];

    try {
      final snapshot = await _firestore
          .collection(approvalQueueCollection)
          .where('approvalStatus', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      debugPrint('Get pending approvals error: $e');
      rethrow;
    }
  }

  /// Watch pending mechanic approval queue (real-time updates)
  Stream<List<Map<String, dynamic>>> watchPendingApprovals() {
    if (_isDemoMode) {
      return Stream.value(<Map<String, dynamic>>[]);
    }
    return _firestore
        .collection(approvalQueueCollection)
        .where('approvalStatus', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  /// Approve a mechanic (admin action)
  Future<void> approveMechanic(String mechanicId, String approvedBy) async {
    if (_isDemoMode) return;

    try {
      final now = DateTime.now();

      // Update mechanic approval status
      await _firestore.collection(mechanicsCollection).doc(mechanicId).update({
        'approvalStatus': 'approved',
        'approvedAt': now.toIso8601String(),
      });

      // Update user to available
      await _firestore.collection(usersCollection).doc(mechanicId).update({
        'isAvailable': true,
      });

      // Update approval queue
      await _firestore
          .collection(approvalQueueCollection)
          .doc(mechanicId)
          .update({
        'approvalStatus': 'approved',
        'reviewedAt': now.toIso8601String(),
        'reviewedBy': approvedBy,
      });

      debugPrint('✅ Mechanic approved: $mechanicId');
    } catch (e) {
      debugPrint('Approve mechanic error: $e');
      rethrow;
    }
  }

  /// Reject a mechanic (admin action)
  Future<void> rejectMechanic({
    required String mechanicId,
    required String rejectionReason,
    required String rejectedBy,
  }) async {
    if (_isDemoMode) return;

    try {
      final now = DateTime.now();

      // Update mechanic approval status
      await _firestore.collection(mechanicsCollection).doc(mechanicId).update({
        'approvalStatus': 'rejected',
        'rejectionReason': rejectionReason,
        'approvedAt': now.toIso8601String(),
      });

      // Update approval queue
      await _firestore
          .collection(approvalQueueCollection)
          .doc(mechanicId)
          .update({
        'approvalStatus': 'rejected',
        'rejectionReason': rejectionReason,
        'reviewedAt': now.toIso8601String(),
        'reviewedBy': rejectedBy,
      });

      debugPrint('❌ Mechanic rejected: $mechanicId - $rejectionReason');
    } catch (e) {
      debugPrint('Reject mechanic error: $e');
      rethrow;
    }
  }

  // ─── Assistance Requests ────────────────────────────────────────

  Map<String, dynamic> _asMapData(Object? raw) {
    if (raw == null) return {};
    if (raw is Map<String, dynamic>) return raw;
    return Map<String, dynamic>.from(raw as Map);
  }

  /// Stream of requests for a specific driver.
  Stream<List<AssistanceRequest>> getDriverRequests(String driverId) {
    if (_isDemoMode) return _demo.getDriverRequests(driverId);
    return _firestore
        .collection(requestsCollection)
        .where('driverId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(
              (d) => AssistanceRequest.fromMap(_asMapData(d.data()), d.id),
            )
            .toList());
  }

  /// Stream of all pending requests (for mechanics).
  Stream<List<AssistanceRequest>> getPendingRequests() {
    if (_isDemoMode) return _demo.getPendingRequests();
    return _firestore
        .collection(requestsCollection)
        .where('status', isEqualTo: RequestStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(
              (d) => AssistanceRequest.fromMap(_asMapData(d.data()), d.id),
            )
            .toList());
  }

  /// Stream of requests assigned to a specific mechanic.
  Stream<List<AssistanceRequest>> getMechanicRequests(String mechanicId) {
    if (_isDemoMode) return _demo.getMechanicRequests(mechanicId);
    return _firestore
        .collection(requestsCollection)
        .where('mechanicId', isEqualTo: mechanicId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(
              (d) => AssistanceRequest.fromMap(_asMapData(d.data()), d.id),
            )
            .toList());
  }

  /// All assistance requests (admin overview), newest first.
  Stream<List<AssistanceRequest>> streamAllRequests({int limit = 25}) {
    if (_isDemoMode) return _demo.streamAllRequests();
    return _firestore
        .collection(requestsCollection)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map(
              (d) => AssistanceRequest.fromMap(_asMapData(d.data()), d.id),
            )
            .toList());
  }

  /// Create a new assistance request.
  Future<String> createRequest(AssistanceRequest request) async {
    if (_isDemoMode) return _demo.createRequest(request);
    final ref = _firestore.collection(requestsCollection).doc();
    final id = ref.id;
    await ref.set(request.copyWith(id: id).toMap());
    return id;
  }

  /// Update the status of a request.
  Future<void> updateRequestStatus(
    String requestId,
    RequestStatus status, {
    String? mechanicId,
  }) async {
    if (_isDemoMode) {
      return _demo.updateRequestStatus(requestId, status,
          mechanicId: mechanicId);
    }
    final now = DateTime.now().toIso8601String();
    final updates = <String, dynamic>{
      'status': status.name,
    };
    if (mechanicId != null) {
      updates['mechanicId'] = mechanicId;
    }
    if (status == RequestStatus.accepted) {
      updates['acceptedAt'] = now;
    }
    if (status == RequestStatus.inProgress) {
      updates['startedAt'] = now;
    }
    if (status == RequestStatus.completed) {
      updates['completedAt'] = now;
    }
    await _firestore.collection(requestsCollection).doc(requestId).update(updates);
  }

  // ─── Diagnoses ──────────────────────────────────────────────────

  /// Stream of diagnoses for a specific driver.
  Stream<List<Diagnosis>> getDriverDiagnoses(String driverId) {
    if (_isDemoMode) return _demo.getDriverDiagnoses(driverId);
    return _firestore
        .collection(diagnosesCollection)
        .where('driverId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Diagnosis.fromMap(_asMapData(d.data()), d.id))
            .toList());
  }

  /// Stream of all diagnoses (admin view).
  Stream<List<Diagnosis>> getAllDiagnoses() {
    if (_isDemoMode) return _demo.getAllDiagnoses();
    return _firestore
        .collection(diagnosesCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Diagnosis.fromMap(_asMapData(d.data()), d.id))
            .toList());
  }

  /// Save a diagnosis result.
  Future<String> saveDiagnosis(Diagnosis diagnosis) async {
    if (_isDemoMode) return _demo.saveDiagnosis(diagnosis);
    final ref = _firestore.collection(diagnosesCollection).doc();
    final id = ref.id;
    await ref.set(diagnosis.copyWith(id: id).toMap());
    return id;
  }

  // ─── Vehicles ──────────────────────────────────────────────────

  /// Stream of vehicles for a specific driver.
  Stream<List<Vehicle>> getDriverVehicles(String driverId) {
    if (_isDemoMode) return _demo.getDriverVehicles(driverId);
    return _firestore
        .collection(vehiclesCollection)
        .where('ownerId', isEqualTo: driverId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Vehicle.fromMap(_asMapData(d.data()), d.id))
            .toList());
  }

  /// Add a new vehicle.
  Future<String> addVehicle(Vehicle vehicle) async {
    if (_isDemoMode) return _demo.addVehicle(vehicle);
    final ref = _firestore.collection(vehiclesCollection).doc();
    final id = ref.id;
    await ref.set(vehicle.copyWith(id: id).toMap());
    return id;
  }

  // ─── Service Providers ─────────────────────────────────────────

  /// Stream of available service providers.
  Stream<List<ServiceProvider>> getAvailableProviders() {
    if (_isDemoMode) return _demo.getAvailableProviders();
    return Stream.value(
      List<ServiceProvider>.from(DemoDataService.demoProviders),
    ).asBroadcastStream();
  }

  /// Get nearest service providers.
  Future<List<ServiceProvider>> getNearestProviders(
    double latitude, double longitude, {int limit = 10}) async {
    return _demo.getNearestProviders(latitude, longitude, limit: limit);
  }

  // ─── Users (Admin) ─────────────────────────────────────────────

  /// Stream of all users (admin dashboard).
  Stream<List<AppUser>> getAllUsers() {
    if (_isDemoMode) return _demo.getAllUsers();
    return _firestore.collection(usersCollection).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => AppUser.fromMap(_asMapData(doc.data()), doc.id))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  /// Get dashboard statistics.
  Future<Map<String, int>> getDashboardStats() async {
    if (_isDemoMode) return _demo.getDashboardStats();

    try {
      final usersSnap = await _firestore.collection(usersCollection).get();
      var drivers = 0;
      var mechanics = 0;
      for (final doc in usersSnap.docs) {
        final role = doc.data()['role'] as String?;
        if (role == UserRole.driver.name) {
          drivers++;
        } else if (role == UserRole.mechanic.name) {
          mechanics++;
        }
      }

      var pendingApprovals = 0;
      try {
        final pend = await _firestore
            .collection(approvalQueueCollection)
            .where('approvalStatus', isEqualTo: 'pending')
            .get();
        pendingApprovals = pend.docs.length;
      } catch (e) {
        debugPrint('Pending approvals count error: $e');
      }

      var totalRequests = 0;
      var totalDiagnoses = 0;
      try {
        totalRequests =
            (await _firestore.collection(requestsCollection).get()).docs.length;
      } catch (e) {
        debugPrint('Requests count error: $e');
      }
      try {
        totalDiagnoses =
            (await _firestore.collection(diagnosesCollection).get()).docs.length;
      } catch (e) {
        debugPrint('Diagnoses count error: $e');
      }

      return {
        'totalUsers': usersSnap.docs.length,
        'drivers': drivers,
        'mechanics': mechanics,
        'totalRequests': totalRequests,
        'totalDiagnoses': totalDiagnoses,
        'pendingApprovals': pendingApprovals,
      };
    } catch (e) {
      debugPrint('getDashboardStats error: $e');
      rethrow;
    }
  }

}
