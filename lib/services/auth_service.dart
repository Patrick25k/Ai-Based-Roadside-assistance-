import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/driver_model.dart';
import '../models/mechanic_model.dart';
import '../models/user_model.dart';
import '../config/admin_registration_config.dart';
import 'demo_data_service.dart';
import 'storage_service.dart';

/// Authentication service supporting both Firebase Auth and demo mode.
///
/// When [DemoDataService.isDemoMode] is true, authentication is handled
/// in-memory without Firebase. Otherwise, delegates to Firebase Auth.
class AuthService extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;
  String _currentVerificationId = ''; // For phone OTP verification

  /// Current authenticated user (null if not logged in).
  AppUser? get currentUser => _currentUser;

  /// Whether an auth operation is in progress.
  bool get isLoading => _isLoading;

  /// Whether user is authenticated.
  bool get isAuthenticated => _currentUser != null;

  /// Whether running in demo mode.
  bool get isDemoMode => DemoDataService().isDemoMode;

  /// Sign in with email and password.
  ///
  /// In demo mode, checks against demo credentials.
  /// In production mode, delegates to Firebase Auth.
  Future<AppUser?> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (isDemoMode) {
        return await _demoSignIn(email, password);
      } else {
        return await _firebaseSignIn(email, password);
      }
    } catch (e) {
      debugPrint('Sign in error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register a new user.
  Future<AppUser?> register({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
    required UserRole role,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (isDemoMode) {
        return await _demoRegister(
          email: email,
          displayName: displayName,
          phoneNumber: phoneNumber,
          role: role,
        );
      } else {
        return await _firebaseRegister(
          email: email,
          password: password,
          displayName: displayName,
          phoneNumber: phoneNumber,
          role: role,
        );
      }
    } catch (e) {
      debugPrint('Register error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register a new **admin** account (invite code required; see [AdminRegistrationConfig]).
  Future<AppUser?> registerAdmin({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
    required String inviteCode,
  }) async {
    final trimmedInvite = inviteCode.trim();
    if (trimmedInvite != AdminRegistrationConfig.inviteToken) {
      throw Exception('Invalid admin invite code');
    }

    _isLoading = true;
    notifyListeners();

    try {
      if (isDemoMode) {
        return await _demoRegister(
          email: email,
          displayName: displayName,
          phoneNumber: phoneNumber,
          role: UserRole.admin,
        );
      }

      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email.trim(), password: password);
      final uid = credential.user!.uid;
      final now = DateTime.now();

      final userData = <String, dynamic>{
        'uid': uid,
        'email': email.trim(),
        'displayName': displayName,
        'phoneNumber': phoneNumber,
        'role': UserRole.admin.name,
        'profileImageUrl': '',
        'latitude': 0.0,
        'longitude': 0.0,
        'isAvailable': true,
        'createdAt': now.toIso8601String(),
        'registrationInviteToken': AdminRegistrationConfig.inviteToken,
      };

      await FirebaseFirestore.instance.collection('users').doc(uid).set(userData);

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'registrationInviteToken': FieldValue.delete(),
      });

      final snap =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snap.data();
      if (data == null) {
        throw Exception('User document missing after registration');
      }

      _currentUser = AppUser.fromMap(data, uid);
      return _currentUser;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase auth error: ${e.code} - ${e.message}');
      throw Exception('Registration failed: ${e.message}');
    } catch (e) {
      debugPrint('registerAdmin error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Quick demo login by role.
  Future<AppUser?> demoLoginAs(UserRole role) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      switch (role) {
        case UserRole.driver:
          _currentUser = DemoDataService.demoDriver;
          break;
        case UserRole.mechanic:
          _currentUser = DemoDataService.demoMechanic;
          break;
        case UserRole.admin:
          _currentUser = DemoDataService.demoAdmin;
          break;
      }

      return _currentUser;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    if (!isDemoMode) {
      await FirebaseAuth.instance.signOut();
    }
    _currentUser = null;
    notifyListeners();
  }

  /// Update user location.
  Future<void> updateLocation(double latitude, double longitude) async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      latitude: latitude,
      longitude: longitude,
    );
    notifyListeners();
  }

  /// Toggle mechanic availability (persists to Firestore when not in demo mode).
  Future<void> toggleAvailability() async {
    if (_currentUser == null) return;
    final next = !_currentUser!.isAvailable;
    _currentUser = _currentUser!.copyWith(isAvailable: next);
    notifyListeners();

    if (!isDemoMode) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(_currentUser!.uid)
            .update({'isAvailable': next});
      } catch (e) {
        debugPrint('toggleAvailability Firestore: $e');
      }
    }
  }

  // ─── Demo Mode Implementations ────────────────────────────────

  Future<AppUser?> _demoSignIn(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Find matching demo user
    final users = DemoDataService.allDemoUsers;
    final match = users.where((u) => u.email == email).toList();

    if (match.isEmpty) {
      throw Exception('No account found with this email. Try demo@driver.com');
    }

    _currentUser = match.first;
    return _currentUser;
  }

  Future<AppUser?> _demoRegister({
    required String email,
    required String displayName,
    required String phoneNumber,
    required UserRole role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    _currentUser = AppUser(
      uid: 'demo-${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: displayName,
      phoneNumber: phoneNumber,
      role: role,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }

  // ─── Firebase Mode Implementations ────────────────────────────

  Future<AppUser?> _firebaseSignIn(String email, String password) async {
    try {
      // Sign in with email and password
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      // Fetch user data from Firestore
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      if (!doc.exists) {
        throw Exception('User data not found in Firestore');
      }

      final userData = doc.data() as Map<String, dynamic>;
      final role = UserRole.values.byName(userData['role'] ?? 'driver');

      // Load role-specific data
      AppUser user;
      if (role == UserRole.driver) {
        final driverDoc = await FirebaseFirestore.instance
            .collection('drivers')
            .doc(credential.user!.uid)
            .get();
        user = Driver.fromMap(
          {'uid': credential.user!.uid, ...userData, ...?driverDoc.data()},
          credential.user!.uid,
        );
      } else if (role == UserRole.mechanic) {
        final mechanicDoc = await FirebaseFirestore.instance
            .collection('mechanics')
            .doc(credential.user!.uid)
            .get();
        final mechanicData = mechanicDoc.data() ?? {};
        
        // Check if mechanic is approved
        final approvalStatus = mechanicData['approvalStatus'] ?? 'pending';
        if (approvalStatus != 'approved') {
          throw Exception('Your account is awaiting approval. Please try again later.');
        }
        
        user = Mechanic.fromMap(
          {'uid': credential.user!.uid, ...userData, ...mechanicData},
          credential.user!.uid,
        );
      } else {
        user = AppUser.fromMap(userData, credential.user!.uid);
      }

      _currentUser = user;
      return _currentUser;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase auth error: ${e.code} - ${e.message}');
      throw Exception('Sign in failed: ${e.message}');
    } catch (e) {
      debugPrint('Firebase sign in error: $e');
      rethrow;
    }
  }

  Future<AppUser?> _firebaseRegister({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
    required UserRole role,
  }) async {
    try {
      // Create Firebase Auth user
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      // Create user document in Firestore
      final uid = credential.user!.uid;
      final now = DateTime.now();

      final userData = {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'phoneNumber': phoneNumber,
        'role': role.name,
        'profileImageUrl': '',
        'latitude': 0.0,
        'longitude': 0.0,
        'isAvailable': true,
        'createdAt': now.toIso8601String(),
      };

      // Save user document
      await FirebaseFirestore.instance.collection('users').doc(uid).set(userData);

      // Create role-specific user
      AppUser user = AppUser.fromMap(userData, uid);
      _currentUser = user;
      return _currentUser;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase auth error: ${e.code} - ${e.message}');
      throw Exception('Registration failed: ${e.message}');
    } catch (e) {
      debugPrint('Firebase register error: $e');
      rethrow;
    }
  }

  /// Request OTP for phone number authentication.
  /// 
  /// In demo mode, use: 123456
  /// In production, Firebase sends SMS OTP to the provided phone number.
  Future<void> requestPhoneOTP(String phoneNumber) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (isDemoMode) {
        debugPrint('📱 Demo OTP for $phoneNumber: 123456');
        await Future.delayed(const Duration(milliseconds: 800));
        return;
      }

      // Firebase phone verification
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (credential) async {
          // Auto-sign in (usually on Android)
          await FirebaseAuth.instance.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          throw Exception('Phone verification failed: ${e.message}');
        },
        codeSent: (verificationId, resendToken) {
          // Store verification ID for OTP verification
          _currentVerificationId = verificationId;
          debugPrint('✅ OTP sent to $phoneNumber');
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _currentVerificationId = verificationId;
        },
      );
    } catch (e) {
      debugPrint('Phone OTP request error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Verify OTP and sign in user.
  /// 
  /// Returns the authenticated user after verification.
  Future<AppUser?> verifyOTPAndSignIn(String otp) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (isDemoMode) {
        // In demo mode, any OTP verification succeeds
        if (otp == '123456') {
          await Future.delayed(const Duration(milliseconds: 800));
          return _currentUser ?? DemoDataService.demoDriver;
        } else {
          throw Exception('Invalid OTP. Demo OTP is 123456');
        }
      }

      if (_currentVerificationId.isEmpty) {
        throw Exception('No verification ID available. Call requestPhoneOTP first.');
      }

      // Sign in with OTP
      final credential = PhoneAuthProvider.credential(
        verificationId: _currentVerificationId,
        smsCode: otp,
      );

      final userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      // Fetch user data
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!doc.exists) {
        throw Exception('User not found');
      }

      _currentUser = AppUser.fromMap(
        doc.data() as Map<String, dynamic>,
        userCredential.user!.uid,
      );

      return _currentUser;
    } catch (e) {
      debugPrint('OTP verification error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register driver account.
  Future<Driver?> registerDriver({
    required String fullName,
    required String phoneNumber,
    required String vehicleType,
    required String vehicleBodyType,
    required String licensePlateNumber,
    required String password,
    String? email,
    String? vehicleModel,
    String? vehicleColor,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final driverId = 'driver_${now.millisecondsSinceEpoch}';
      final driverEmail = email ?? '$fullName@driver.local'.toLowerCase();

      final driver = Driver(
        uid: driverId,
        email: driverEmail,
        displayName: fullName,
        phoneNumber: phoneNumber,
        vehicleType: vehicleType,
        vehicleBodyType: vehicleBodyType,
        licensePlateNumber: licensePlateNumber,
        vehicleModel: vehicleModel,
        vehicleColor: vehicleColor,
        createdAt: now,
      );

      if (isDemoMode) {
        _currentUser = driver;
        return driver;
      }

      final trimmedEmail = (email ?? '').trim();
      if (trimmedEmail.isEmpty) {
        throw Exception('Email is required');
      }
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }

      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: trimmedEmail, password: password);
      final uid = credential.user!.uid;

      // Create user document
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'email': trimmedEmail,
        'displayName': fullName,
        'phoneNumber': phoneNumber,
        'role': 'driver',
        'profileImageUrl': '',
        'latitude': 0.0,
        'longitude': 0.0,
        'isAvailable': true,
        'createdAt': now.toIso8601String(),
      });

      // Create driver-specific document
      await FirebaseFirestore.instance.collection('drivers').doc(uid).set({
        'vehicleType': vehicleType,
        'vehicleBodyType': vehicleBodyType,
        'licensePlateNumber': licensePlateNumber,
        'vehicleModel': vehicleModel,
        'vehicleColor': vehicleColor,
        'diagnosisHistory': [],
        'totalRequests': 0,
        'averageRating': 0.0,
        'createdAt': now.toIso8601String(),
      });

      final registered = Driver(
        uid: uid,
        email: trimmedEmail,
        displayName: fullName,
        phoneNumber: phoneNumber,
        vehicleType: vehicleType,
        vehicleBodyType: vehicleBodyType,
        licensePlateNumber: licensePlateNumber,
        vehicleModel: vehicleModel,
        vehicleColor: vehicleColor,
        createdAt: now,
      );

      _currentUser = registered;
      return registered;
    } catch (e) {
      debugPrint('Register driver error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register mechanic account.
  /// 
  /// Mechanics are created with pending approval status and cannot login
  /// until an admin approves their account.
  Future<Mechanic?> registerMechanic({
    required String fullName,
    required String phoneNumber,
    required String garageName,
    required String specialization,
    required int yearsOfExperience,
    required String rdbCertificateName,
    required String password,
    String? email,
    List<String> serviceAreas = const [],
    File? certificateFile,
    String? rdbCertificateUrl,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final mechanicId = 'mechanic_${now.millisecondsSinceEpoch}';
      final mechanicEmail = email ?? '$fullName@garage.local'.toLowerCase();

      if (isDemoMode) {
        final url = rdbCertificateUrl ?? '';
        final mechanic = Mechanic(
          uid: mechanicId,
          email: mechanicEmail,
          displayName: fullName,
          phoneNumber: phoneNumber,
          garageName: garageName,
          specialization: specialization,
          yearsOfExperience: yearsOfExperience,
          rdbCertificateUrl: url,
          rdbCertificateName: rdbCertificateName,
          approvalStatus: MechanicApprovalStatus.pending,
          createdAt: now,
          serviceAreas: serviceAreas,
        );
        return mechanic;
      }

      final trimmedEmail = (email ?? '').trim();
      if (trimmedEmail.isEmpty) {
        throw Exception('Email is required');
      }
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }
      if (certificateFile == null || !await certificateFile.exists()) {
        throw Exception('PDF certificate file is required');
      }

      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: trimmedEmail, password: password);
      final uid = credential.user!.uid;

      final certificateUrl = await StorageService().uploadRDBCertificate(
        mechanicId: uid,
        certificateFile: certificateFile,
        fileName: rdbCertificateName,
      );

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'email': trimmedEmail,
        'displayName': fullName,
        'phoneNumber': phoneNumber,
        'role': 'mechanic',
        'profileImageUrl': '',
        'latitude': 0.0,
        'longitude': 0.0,
        'isAvailable': false,
        'createdAt': now.toIso8601String(),
      });

      await FirebaseFirestore.instance.collection('mechanics').doc(uid).set({
        'garageName': garageName,
        'specialization': specialization,
        'yearsOfExperience': yearsOfExperience,
        'rdbCertificateUrl': certificateUrl,
        'rdbCertificateName': rdbCertificateName,
        'approvalStatus': 'pending',
        'rejectionReason': null,
        'approvedAt': null,
        'jobHistory': [],
        'totalJobsCompleted': 0,
        'averageRating': 0.0,
        'serviceAreas': serviceAreas,
        'createdAt': now.toIso8601String(),
      });

      await FirebaseFirestore.instance.collection('approval_queue').doc(uid).set({
        'mechanicId': uid,
        'displayName': fullName,
        'phoneNumber': phoneNumber,
        'garageName': garageName,
        'specialization': specialization,
        'yearsOfExperience': yearsOfExperience,
        'rdbCertificateName': rdbCertificateName,
        'rdbCertificateUrl': certificateUrl,
        'approvalStatus': 'pending',
        'createdAt': now.toIso8601String(),
        'reviewedAt': null,
        'reviewedBy': null,
      });

      await FirebaseAuth.instance.signOut();

      final mechanic = Mechanic(
        uid: uid,
        email: trimmedEmail,
        displayName: fullName,
        phoneNumber: phoneNumber,
        garageName: garageName,
        specialization: specialization,
        yearsOfExperience: yearsOfExperience,
        rdbCertificateUrl: certificateUrl,
        rdbCertificateName: rdbCertificateName,
        approvalStatus: MechanicApprovalStatus.pending,
        createdAt: now,
        serviceAreas: serviceAreas,
      );

      return mechanic;
    } catch (e) {
      debugPrint('Register mechanic error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
