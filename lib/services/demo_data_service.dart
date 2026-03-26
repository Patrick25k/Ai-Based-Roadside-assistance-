import 'dart:async';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../models/diagnosis_model.dart';
import '../models/service_provider_model.dart';
import '../models/assistance_request_model.dart';

/// In-memory demo data service for running the app without Firebase.
///
/// Provides mock data streams that mirror Firestore behavior, enabling
/// full UI testing and demonstration without a live backend.
class DemoDataService {
  static final DemoDataService _instance = DemoDataService._internal();
  factory DemoDataService() => _instance;
  DemoDataService._internal();

  bool _isDemoMode = false;
  bool get isDemoMode => _isDemoMode;
  void enableDemoMode() => _isDemoMode = true;

  // ─── In-memory stores ──────────────────────────────────────────
  final List<AssistanceRequest> _requests = [];
  final List<Diagnosis> _diagnoses = [];
  final List<Vehicle> _vehicles = [];

  final _requestsController =
      StreamController<List<AssistanceRequest>>.broadcast();
  final _diagnosesController =
      StreamController<List<Diagnosis>>.broadcast();

  // ─── Demo Users ────────────────────────────────────────────────
  static AppUser demoDriver = AppUser(
    uid: 'demo-driver-001',
    email: 'demo@driver.com',
    displayName: 'Alex Driver',
    phoneNumber: '+254712345678',
    role: UserRole.driver,
    latitude: -1.2921,
    longitude: 36.8219,
    isAvailable: true,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  );

  static AppUser demoMechanic = AppUser(
    uid: 'demo-mechanic-001',
    email: 'demo@mechanic.com',
    displayName: 'Sam Mechanic',
    phoneNumber: '+254723456789',
    role: UserRole.mechanic,
    latitude: -1.2850,
    longitude: 36.8300,
    isAvailable: true,
    createdAt: DateTime.now().subtract(const Duration(days: 45)),
  );

  static AppUser demoAdmin = AppUser(
    uid: 'demo-admin-001',
    email: 'demo@admin.com',
    displayName: 'Admin User',
    phoneNumber: '+254734567890',
    role: UserRole.admin,
    latitude: -1.2900,
    longitude: 36.8200,
    isAvailable: true,
    createdAt: DateTime.now().subtract(const Duration(days: 60)),
  );

  static final List<AppUser> allDemoUsers = [
    demoDriver,
    demoMechanic,
    demoAdmin,
    AppUser(
      uid: 'demo-driver-002',
      email: 'jane@driver.com',
      displayName: 'Jane Mwangi',
      phoneNumber: '+254745678901',
      role: UserRole.driver,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    AppUser(
      uid: 'demo-mechanic-002',
      email: 'kip@mechanic.com',
      displayName: 'Kip Ochieng',
      phoneNumber: '+254756789012',
      role: UserRole.mechanic,
      latitude: -1.3000,
      longitude: 36.8100,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    AppUser(
      uid: 'demo-driver-003',
      email: 'amina@driver.com',
      displayName: 'Amina Hassan',
      phoneNumber: '+254767890123',
      role: UserRole.driver,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  // ─── Demo Service Providers ────────────────────────────────────
  static final List<ServiceProvider> demoProviders = [
    ServiceProvider(
      id: 'sp-001',
      userId: 'demo-mechanic-001',
      businessName: 'QuickFix Auto Garage',
      specialization: 'Engine & Transmission',
      latitude: -1.2850,
      longitude: 36.8300,
      rating: 4.8,
      completedJobs: 127,
      isAvailable: true,
      phoneNumber: '+254723456789',
      services: ['Engine Repair', 'Transmission', 'Oil Change', 'Diagnostics'],
    ),
    ServiceProvider(
      id: 'sp-002',
      userId: 'demo-mechanic-002',
      businessName: 'Kip\'s Brake & Tire',
      specialization: 'Brakes & Suspension',
      latitude: -1.3000,
      longitude: 36.8100,
      rating: 4.6,
      completedJobs: 89,
      isAvailable: true,
      phoneNumber: '+254756789012',
      services: ['Brake Service', 'Tire Change', 'Wheel Alignment', 'Suspension'],
    ),
    ServiceProvider(
      id: 'sp-003',
      userId: 'demo-mechanic-003',
      businessName: 'Nairobi Tow & Rescue',
      specialization: 'Towing & Recovery',
      latitude: -1.2780,
      longitude: 36.8400,
      rating: 4.9,
      completedJobs: 215,
      isAvailable: true,
      phoneNumber: '+254778901234',
      services: ['Towing', 'Roadside Rescue', 'Jump Start', 'Fuel Delivery'],
    ),
    ServiceProvider(
      id: 'sp-004',
      userId: 'demo-mechanic-004',
      businessName: 'ElectroCar Solutions',
      specialization: 'Electrical & Battery',
      latitude: -1.2960,
      longitude: 36.8150,
      rating: 4.5,
      completedJobs: 62,
      isAvailable: true,
      phoneNumber: '+254789012345',
      services: ['Battery Replacement', 'Electrical Diagnosis', 'Alternator Repair'],
    ),
  ];

  // ─── Initialize demo data ─────────────────────────────────────
  void initializeDemoData() {
    _requests.clear();
    _diagnoses.clear();
    _vehicles.clear();

    // Add sample vehicles
    _vehicles.addAll([
      Vehicle(
        id: 'v-001',
        ownerId: 'demo-driver-001',
        make: VehicleMake.toyota,
        model: VehicleModel.corolla,
        year: 2021,
        licensePlate: 'KDG 234A',
        mileage: 45000,
      ),
      Vehicle(
        id: 'v-002',
        ownerId: 'demo-driver-001',
        make: VehicleMake.toyota,
        model: VehicleModel.rav4,
        year: 2023,
        licensePlate: 'KDJ 567B',
        mileage: 12000,
      ),
    ]);

    // Add sample diagnoses
    _diagnoses.addAll([
      Diagnosis(
        id: 'diag-001',
        vehicleId: 'v-001',
        driverId: 'demo-driver-001',
        symptoms: ['Engine overheating', 'Coolant leak visible'],
        predictedIssue: 'Engine Overheating',
        confidenceScore: 0.92,
        severity: DiagnosisSeverity.critical,
        recommendation: 'Stop driving immediately. Allow engine to cool. Check coolant level.',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        isOfflineDiagnosis: true,
      ),
      Diagnosis(
        id: 'diag-002',
        vehicleId: 'v-001',
        driverId: 'demo-driver-001',
        symptoms: ['Brake noise (squealing/grinding)', 'Vibration when braking'],
        predictedIssue: 'Brake System Issue',
        confidenceScore: 0.85,
        severity: DiagnosisSeverity.high,
        recommendation: 'Inspect brake pads and rotors. Do not drive if brakes feel unresponsive.',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        isOfflineDiagnosis: false,
      ),
      Diagnosis(
        id: 'diag-003',
        vehicleId: 'v-002',
        driverId: 'demo-driver-001',
        symptoms: ['AC not working'],
        predictedIssue: 'HVAC/Comfort System',
        confidenceScore: 0.78,
        severity: DiagnosisSeverity.low,
        recommendation: 'Check AC refrigerant level and compressor operation.',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        isOfflineDiagnosis: true,
      ),
    ]);

    // Add sample requests
    _requests.addAll([
      AssistanceRequest(
        id: 'req-001',
        driverId: 'demo-driver-001',
        mechanicId: 'demo-mechanic-001',
        diagnosisId: 'diag-001',
        description: 'Engine overheating on highway. Pulled over safely.',
        latitude: -1.2890,
        longitude: 36.8250,
        locationDescription: 'Mombasa Road, near City Cabanas',
        status: RequestStatus.inProgress,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        acceptedAt: DateTime.now().subtract(const Duration(minutes: 45)),
      ),
      AssistanceRequest(
        id: 'req-002',
        driverId: 'demo-driver-001',
        description: 'Flat tire, need spare tire assistance.',
        latitude: -1.2750,
        longitude: 36.8350,
        locationDescription: 'Uhuru Highway, near Nyayo Stadium',
        status: RequestStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      AssistanceRequest(
        id: 'req-003',
        driverId: 'demo-driver-002',
        mechanicId: 'demo-mechanic-001',
        description: 'Car won\'t start. Battery seems dead.',
        latitude: -1.2970,
        longitude: 36.8050,
        locationDescription: 'Westlands, Sarit Centre Parking',
        status: RequestStatus.completed,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        acceptedAt: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
        completedAt: DateTime.now().subtract(const Duration(days: 1, hours: 22)),
      ),
      AssistanceRequest(
        id: 'req-004',
        driverId: 'demo-driver-003',
        description: 'Strange engine noise. Needs diagnosis.',
        latitude: -1.3010,
        longitude: 36.8270,
        locationDescription: 'Langata Road, near Carnivore',
        status: RequestStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ]);

    _notifyListeners();
  }

  void _notifyListeners() {
    _requestsController.add(List.unmodifiable(_requests));
    _diagnosesController.add(List.unmodifiable(_diagnoses));
  }

  // ─── Request Operations ────────────────────────────────────────

  Stream<List<AssistanceRequest>> getDriverRequests(String driverId) {
    return Stream.value(
      _requests.where((r) => r.driverId == driverId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    ).asBroadcastStream();
  }

  Stream<List<AssistanceRequest>> getPendingRequests() {
    return Stream.value(
      _requests.where((r) => r.status == RequestStatus.pending).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    ).asBroadcastStream();
  }

  Stream<List<AssistanceRequest>> getMechanicRequests(String mechanicId) {
    return Stream.value(
      _requests.where((r) => r.mechanicId == mechanicId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    ).asBroadcastStream();
  }

  /// All requests (admin dashboard), sorted newest first; updates when demo data changes.
  Stream<List<AssistanceRequest>> streamAllRequests() async* {
    yield List<AssistanceRequest>.from(_requests)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    yield* _requestsController.stream;
  }

  Future<String> createRequest(AssistanceRequest request) async {
    final id = 'req-${DateTime.now().millisecondsSinceEpoch}';
    _requests.add(request.copyWith(id: id));
    _notifyListeners();
    return id;
  }

  Future<void> updateRequestStatus(
    String requestId,
    RequestStatus status, {
    String? mechanicId,
  }) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    _requests[index] = _requests[index].copyWith(
      status: status,
      mechanicId: mechanicId ?? _requests[index].mechanicId,
      acceptedAt: status == RequestStatus.accepted ? DateTime.now() : _requests[index].acceptedAt,
      completedAt: status == RequestStatus.completed ? DateTime.now() : _requests[index].completedAt,
    );
    _notifyListeners();
  }

  // ─── Diagnosis Operations ──────────────────────────────────────

  Stream<List<Diagnosis>> getDriverDiagnoses(String driverId) {
    return Stream.value(
      _diagnoses.where((d) => d.driverId == driverId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    ).asBroadcastStream();
  }

  Stream<List<Diagnosis>> getAllDiagnoses() {
    return Stream.value(
      List<Diagnosis>.from(_diagnoses)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    ).asBroadcastStream();
  }

  Future<String> saveDiagnosis(Diagnosis diagnosis) async {
    final id = 'diag-${DateTime.now().millisecondsSinceEpoch}';
    _diagnoses.add(diagnosis.copyWith(id: id));
    _notifyListeners();
    return id;
  }

  // ─── Vehicle Operations ────────────────────────────────────────

  Stream<List<Vehicle>> getDriverVehicles(String driverId) {
    return Stream.value(
      _vehicles.where((v) => v.ownerId == driverId).toList(),
    ).asBroadcastStream();
  }

  Future<String> addVehicle(Vehicle vehicle) async {
    final id = 'v-${DateTime.now().millisecondsSinceEpoch}';
    _vehicles.add(vehicle.copyWith(id: id));
    return id;
  }

  // ─── Service Provider Operations ───────────────────────────────

  Stream<List<ServiceProvider>> getAvailableProviders() {
    return Stream.value(demoProviders).asBroadcastStream();
  }

  Future<List<ServiceProvider>> getNearestProviders(
    double latitude, double longitude, {int limit = 10}) async {
    final sorted = List<ServiceProvider>.from(demoProviders)
      ..sort((a, b) =>
          a.distanceFrom(latitude, longitude)
              .compareTo(b.distanceFrom(latitude, longitude)));
    return sorted.take(limit).toList();
  }

  // ─── User Management ──────────────────────────────────────────

  Stream<List<AppUser>> getAllUsers() {
    return Stream.value(allDemoUsers).asBroadcastStream();
  }

  Future<Map<String, int>> getDashboardStats() async {
    final drivers = allDemoUsers.where((u) => u.role == UserRole.driver).length;
    final mechanics = allDemoUsers.where((u) => u.role == UserRole.mechanic).length;
    return {
      'totalUsers': allDemoUsers.length,
      'drivers': drivers,
      'mechanics': mechanics,
      'totalRequests': _requests.length,
      'totalDiagnoses': _diagnoses.length,
    };
  }
}
