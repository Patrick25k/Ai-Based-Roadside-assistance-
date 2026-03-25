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
  Future<List<AppUser>> getAllUsers({UserRole? filterRole}) async {
    if (_isDemoMode) return _demo.allDemoUsers;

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
          final driverData = doc.data() as Map<String, dynamic>;
          final userDoc =
              await _firestore.collection(usersCollection).doc(doc.id).get();
          if (userDoc.exists) {
            final userData = userDoc.data() as Map<String, dynamic>;
            drivers.add(Driver.fromMap({...userData, ...driverData}));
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
          final mechanicData = doc.data() as Map<String, dynamic>;
          final userDoc =
              await _firestore.collection(usersCollection).doc(doc.id).get();
          if (userDoc.exists) {
            final userData = userDoc.data() as Map<String, dynamic>;
            mechanics.add(Mechanic.fromMap({...userData, ...mechanicData}));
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

  /// Stream of requests for a specific driver.
  Stream<List<AssistanceRequest>> getDriverRequests(String driverId) {
    if (_isDemoMode) return _demo.getDriverRequests(driverId);
    throw _firebaseNotReady();
  }

  /// Stream of all pending requests (for mechanics).
  Stream<List<AssistanceRequest>> getPendingRequests() {
    if (_isDemoMode) return _demo.getPendingRequests();
    throw _firebaseNotReady();
  }

  /// Stream of requests assigned to a specific mechanic.
  Stream<List<AssistanceRequest>> getMechanicRequests(String mechanicId) {
    if (_isDemoMode) return _demo.getMechanicRequests(mechanicId);
    throw _firebaseNotReady();
  }

  /// Create a new assistance request.
  Future<String> createRequest(AssistanceRequest request) async {
    if (_isDemoMode) return _demo.createRequest(request);
    throw _firebaseNotReady();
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
    throw _firebaseNotReady();
  }

  // ─── Diagnoses ──────────────────────────────────────────────────

  /// Stream of diagnoses for a specific driver.
  Stream<List<Diagnosis>> getDriverDiagnoses(String driverId) {
    if (_isDemoMode) return _demo.getDriverDiagnoses(driverId);
    throw _firebaseNotReady();
  }

  /// Stream of all diagnoses (admin view).
  Stream<List<Diagnosis>> getAllDiagnoses() {
    if (_isDemoMode) return _demo.getAllDiagnoses();
    throw _firebaseNotReady();
  }

  /// Save a diagnosis result.
  Future<String> saveDiagnosis(Diagnosis diagnosis) async {
    if (_isDemoMode) return _demo.saveDiagnosis(diagnosis);
    throw _firebaseNotReady();
  }

  // ─── Vehicles ──────────────────────────────────────────────────

  /// Stream of vehicles for a specific driver.
  Stream<List<Vehicle>> getDriverVehicles(String driverId) {
    if (_isDemoMode) return _demo.getDriverVehicles(driverId);
    throw _firebaseNotReady();
  }

  /// Add a new vehicle.
  Future<String> addVehicle(Vehicle vehicle) async {
    if (_isDemoMode) return _demo.addVehicle(vehicle);
    throw _firebaseNotReady();
  }

  // ─── Service Providers ─────────────────────────────────────────

  /// Stream of available service providers.
  Stream<List<ServiceProvider>> getAvailableProviders() {
    if (_isDemoMode) return _demo.getAvailableProviders();
    throw _firebaseNotReady();
  }

  /// Get nearest service providers.
  Future<List<ServiceProvider>> getNearestProviders(
    double latitude, double longitude, {int limit = 10}) async {
    if (_isDemoMode) {
      return _demo.getNearestProviders(latitude, longitude, limit: limit);
    }
    throw _firebaseNotReady();
  }

  // ─── Users (Admin) ─────────────────────────────────────────────

  /// Stream of all users (admin dashboard).
  Stream<List<AppUser>> getAllUsers() {
    if (_isDemoMode) return _demo.getAllUsers();
    throw _firebaseNotReady();
  }

  /// Get dashboard statistics.
  Future<Map<String, int>> getDashboardStats() async {
    if (_isDemoMode) return _demo.getDashboardStats();
    throw _firebaseNotReady();
  }

  // ─── Helpers ───────────────────────────────────────────────────

  UnimplementedError _firebaseNotReady() {
    return UnimplementedError(
      'Firebase not configured. Set useFirebase=true in main.dart '
      'after adding your Firebase project credentials.',
    );
  }
}
