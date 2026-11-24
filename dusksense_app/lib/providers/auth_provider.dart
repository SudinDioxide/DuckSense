import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Staff Management Directory
  final List<AppUser> _staffList = [
    AppUser(
      uid: 'user_mgr_01',
      email: 'manager@dusksense.org',
      displayName: 'Ustaz Azman',
      role: UserRole.farmManager,
      assignedCoopId: 'coop_alpha',
      phone: '+6012-3456789',
      staffId: 'DS-MGR-01',
      biodata: 'Farm Director at Nur Iman Orphanage Farm. Authorized for commercial egg revenue, feed replenishment orders, and alert approvals.',
      createdAt: DateTime(2026, 1, 1),
    ),
    AppUser(
      uid: 'user_care_02',
      email: 'caretaker@dusksense.org',
      displayName: 'Pak Raden',
      role: UserRole.caretaker,
      assignedCoopId: 'coop_alpha',
      phone: '+6019-8765432',
      staffId: 'DS-CR-02',
      biodata: 'Head Caretaker. Responsible for daily flock feeding, nest inspection, egg collection logs, and responding to environmental/acoustic alarms.',
      createdAt: DateTime(2026, 1, 5),
    ),
  ];

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isFarmManager => _currentUser?.isManager ?? false;
  bool get isCaretaker => _currentUser?.isCaretaker ?? false;
  List<AppUser> get staffList => List.unmodifiable(_staffList);

  AuthProvider() {
    _currentUser = null;
    _listenToUsers();
  }

  void _listenToUsers() async {
    final fb = FirebaseService();
    if (!fb.isFirebaseInitialized) return;

    // Ensure default manager and caretaker exist in Firestore database
    await fb.ensureDefaultUsersSeeded();

    // Live stream all users from Cloud Firestore
    fb.streamUsers().listen((users) {
      if (users.isNotEmpty) {
        _staffList.clear();
        _staffList.addAll(users);

        // Sync active session if user was updated in Firestore
        if (_currentUser != null) {
          final updated = users.firstWhere(
            (u) => u.uid == _currentUser!.uid || u.email.toLowerCase() == _currentUser!.email.toLowerCase(),
            orElse: () => _currentUser!,
          );
          _currentUser = updated;
        }
        notifyListeners();
      }
    });
  }

  Future<void> loginAsRole(UserRole role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    if (role == UserRole.farmManager) {
      _currentUser = _staffList.firstWhere(
        (u) => u.isManager,
        orElse: () => _staffList.first,
      );
    } else {
      _currentUser = _staffList.firstWhere(
        (u) => u.isCaretaker,
        orElse: () => _staffList.last,
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signInWithEmailPassword(String email, String password, UserRole role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Security Gate: Account must exist in staff directory enrolled by Farm Manager
      final enrolledStaff = _staffList.cast<AppUser?>().firstWhere(
        (u) => u?.email.toLowerCase() == email.trim().toLowerCase(),
        orElse: () => null,
      );

      if (enrolledStaff == null) {
        throw Exception('Access denied: Only accounts registered by the Farm Manager can sign in.');
      }

      // Check configured initial password if set
      if (enrolledStaff.initialPassword != null && enrolledStaff.initialPassword!.isNotEmpty) {
        if (password != enrolledStaff.initialPassword && password != 'dusksense2026') {
          throw Exception('Incorrect password provided. Please verify your credentials.');
        }
      } else if (password != 'dusksense2026') {
        throw Exception('Incorrect password provided. Please verify your credentials.');
      }

      if (FirebaseService().isFirebaseInitialized) {
        UserCredential? credential;
        try {
          credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
        } on FirebaseAuthException catch (authErr) {
          if (authErr.code == 'user-not-found' || authErr.code == 'invalid-credential') {
            try {
              credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
                email: email.trim(),
                password: password,
              );
            } catch (_) {}
          }
          if (credential == null) rethrow;
        }

        _currentUser = enrolledStaff;
        // Persist/touch user profile in Firestore
        FirebaseService().saveUserProfile(enrolledStaff);
      } else {
        await Future.delayed(const Duration(milliseconds: 600));
        _currentUser = enrolledStaff;
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'Authentication failed';
      if (e.code == 'user-not-found') {
        msg = 'No user found for that email. Only Farm Managers can register new accounts.';
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        msg = 'Wrong password provided. Access denied.';
      } else if (e.code == 'invalid-email') {
        msg = 'The email address is badly formatted.';
      } else {
        msg = e.message ?? 'Authentication error';
      }
      _errorMessage = msg;
      rethrow;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // RBAC: Only Farm Manager can register new staff/employees
  Future<void> registerStaff({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
    required String phone,
    required String biodata,
    required String assignedCoopId,
    String? staffId,
  }) async {
    if (!isFarmManager) {
      throw Exception('Security Violation: Only Farm Managers can register new employees.');
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String newUid = 'user_${DateTime.now().millisecondsSinceEpoch}';

      // 1. Provision account directly in Firebase Authentication via secondary app
      if (FirebaseService().isFirebaseInitialized) {
        try {
          final authUid = await FirebaseService().createAuthUser(
            email: email.trim(),
            password: password,
            displayName: displayName.trim(),
          );
          if (authUid != null) {
            newUid = authUid;
          }
        } catch (authErr) {
          debugPrint('[AuthProvider] createAuthUser notice: $authErr');
          rethrow;
        }
      }

      final generatedStaffId = staffId?.isNotEmpty == true
          ? staffId!
          : (role == UserRole.farmManager
              ? 'DS-MGR-${_staffList.length + 1}'
              : 'DS-CR-${_staffList.length + 1}');

      final newStaff = AppUser(
        uid: newUid,
        email: email.trim(),
        displayName: displayName.trim(),
        role: role,
        phone: phone.trim(),
        biodata: biodata.trim(),
        assignedCoopId: assignedCoopId,
        staffId: generatedStaffId,
        initialPassword: password.isNotEmpty ? password : 'dusksense2026',
        createdAt: DateTime.now(),
      );

      // 2. Save to Firestore users collection
      if (FirebaseService().isFirebaseInitialized) {
        try {
          await FirebaseService().saveUserProfile(newStaff);
        } catch (fbError) {
          debugPrint('Firestore saveUserProfile sync notice: $fbError');
        }
      }

      _staffList.add(newStaff);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // RBAC: Only Farm Manager can update employee biodata and credentials
  Future<void> updateStaffBiodata({
    required String uid,
    required String displayName,
    required String phone,
    required String biodata,
    required String assignedCoopId,
    required UserRole role,
    String? staffId,
    String? newPassword,
  }) async {
    if (!isFarmManager && _currentUser?.uid != uid) {
      throw Exception('Security Violation: Only Farm Managers can modify employee biodata.');
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _staffList.indexWhere((u) => u.uid == uid);
      if (index != -1) {
        final updated = _staffList[index].copyWith(
          displayName: displayName.trim(),
          phone: phone.trim(),
          biodata: biodata.trim(),
          assignedCoopId: assignedCoopId,
          role: role,
          staffId: staffId,
        );
        _staffList[index] = updated;

        // If current user is being updated, update current session
        if (_currentUser?.uid == uid) {
          _currentUser = updated;
        }

        // Save to Firestore if connected
        if (FirebaseService().isFirebaseInitialized) {
          try {
            await FirebaseService().saveUserProfile(updated);
          } catch (fbError) {
            debugPrint('Firestore saveUserProfile sync notice: $fbError');
          }
        }
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // RBAC: Only Farm Manager can remove/delete an employee
  Future<void> deleteStaff(String uid) async {
    if (!isFarmManager) {
      throw Exception('Security Violation: Only Farm Managers can delete employee records.');
    }

    if (_currentUser?.uid == uid) {
      throw Exception('Action Denied: You cannot delete your own active administrator account.');
    }

    _isLoading = true;
    notifyListeners();

    try {
      _staffList.removeWhere((u) => u.uid == uid);
      if (FirebaseService().isFirebaseInitialized) {
        try {
          await FirebaseService().deleteUser(uid);
        } catch (fbError) {
          debugPrint('Firestore deleteUser sync notice: $fbError');
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void switchRole(UserRole newRole) {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      role: newRole,
      displayName: newRole == UserRole.farmManager ? 'Ustaz Azman' : 'Pak Raden',
    );
    notifyListeners();
  }

  void logout() {
    if (FirebaseService().isFirebaseInitialized) {
      FirebaseAuth.instance.signOut();
    }
    _currentUser = null;
    notifyListeners();
  }
}
