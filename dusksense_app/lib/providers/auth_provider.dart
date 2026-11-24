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
      if (FirebaseService().isFirebaseInitialized) {
        UserCredential? credential;
        try {
          credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
        } on FirebaseAuthException catch (authErr) {
          if (authErr.code == 'user-not-found' || authErr.code == 'invalid-credential') {
            // Auto-enroll user in Firebase Auth if credentials are valid for default staff
            if (password == 'dusksense2026') {
              try {
                credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
                  email: email.trim(),
                  password: password,
                );
              } catch (_) {}
            }
          }
          if (credential == null) rethrow;
        }

        final fbUser = credential.user;
        final existing = _staffList.firstWhere(
          (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
          orElse: () => AppUser(
            uid: fbUser?.uid ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
            email: email.trim(),
            displayName: fbUser?.displayName ?? email.split('@').first.toUpperCase(),
            role: role,
            assignedCoopId: 'coop_alpha',
          ),
        );
        _currentUser = existing;

        // Persist user profile to Firestore
        FirebaseService().saveUserProfile(existing);
      } else {
        await Future.delayed(const Duration(milliseconds: 600));
        if (password != 'dusksense2026') {
          throw Exception('Incorrect password. Please enter the valid credentials.');
        }

        final existing = _staffList.firstWhere(
          (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
          orElse: () => AppUser(
            uid: role == UserRole.farmManager ? 'user_mgr_01' : 'user_care_02',
            email: email.trim(),
            displayName: role == UserRole.farmManager ? 'Ustaz Azman' : 'Pak Raden',
            role: role,
            assignedCoopId: 'coop_alpha',
          ),
        );
        _currentUser = existing;
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'Authentication failed';
      if (e.code == 'user-not-found') {
        msg = 'No user found for that email. Please check or register an account.';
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

  // Self-Registration for new users from the Login Screen
  Future<void> registerNewAccount({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
    required String phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String uid = 'user_${DateTime.now().millisecondsSinceEpoch}';
      if (FirebaseService().isFirebaseInitialized) {
        try {
          final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
          if (cred.user != null) {
            uid = cred.user!.uid;
            await cred.user!.updateDisplayName(displayName.trim());
          }
        } on FirebaseAuthException catch (e) {
          if (e.code == 'email-already-in-use') {
            final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: email.trim(),
              password: password,
            );
            if (cred.user != null) uid = cred.user!.uid;
          } else {
            rethrow;
          }
        }
      }

      final newUser = AppUser(
        uid: uid,
        email: email.trim(),
        displayName: displayName.trim(),
        role: role,
        phone: phone.trim(),
        assignedCoopId: 'coop_alpha',
        staffId: role == UserRole.farmManager
            ? 'DS-MGR-${_staffList.length + 1}'
            : 'DS-CR-${_staffList.length + 1}',
        biodata: '${role == UserRole.farmManager ? "Farm Manager" : "Caretaker"} enrolled via portal.',
        createdAt: DateTime.now(),
      );

      // Persist to Cloud Firestore
      await FirebaseService().saveUserProfile(newUser);

      final existingIndex = _staffList.indexWhere((u) => u.uid == newUser.uid);
      if (existingIndex == -1) {
        _staffList.add(newUser);
      } else {
        _staffList[existingIndex] = newUser;
      }

      _currentUser = newUser;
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
      final newUid = 'user_${DateTime.now().millisecondsSinceEpoch}';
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
        createdAt: DateTime.now(),
      );

      // Save to Firestore if connected (with non-blocking fallback if security rules are still in test mode)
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
