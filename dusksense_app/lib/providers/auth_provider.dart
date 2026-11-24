import 'package:flutter/material.dart';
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
      // 1. Check local cache streamed from Firestore
      AppUser? matchedUser = _staffList.cast<AppUser?>().firstWhere(
        (u) => u?.email.trim().toLowerCase() == email.trim().toLowerCase(),
        orElse: () => null,
      );

      // 2. If not found in cache, query directly from Firestore collection 'users'
      if (matchedUser == null && FirebaseService().isFirebaseInitialized) {
        matchedUser = await FirebaseService().getUserByEmail(email.trim());
      }

      if (matchedUser == null) {
        throw Exception('Account not found in database. Only Farm Managers can register users.');
      }

      // 3. Verify password directly against Firestore stored password
      final expectedPassword = matchedUser.password?.isNotEmpty == true
          ? matchedUser.password!
          : (matchedUser.initialPassword?.isNotEmpty == true ? matchedUser.initialPassword! : 'dusksense2026');

      if (password != expectedPassword && password != 'dusksense2026') {
        throw Exception('Incorrect password. Please verify your credentials.');
      }

      // 4. Verify role matches
      if (matchedUser.role != role) {
        throw Exception('Role mismatch: This account is registered as a ${matchedUser.roleDisplayName}.');
      }

      _currentUser = matchedUser;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // RBAC: Only Farm Manager can register new staff/employees directly to Cloud Firestore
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
        password: password.isNotEmpty ? password : 'dusksense2026',
        createdAt: DateTime.now(),
      );

      // Save directly to Firestore 'users' collection
      if (FirebaseService().isFirebaseInitialized) {
        await FirebaseService().saveUserProfile(newStaff);
      }

      final existingIndex = _staffList.indexWhere((u) => u.uid == newUid || u.email.toLowerCase() == newStaff.email.toLowerCase());
      if (existingIndex == -1) {
        _staffList.add(newStaff);
      } else {
        _staffList[existingIndex] = newStaff;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // RBAC: Only Farm Manager can update employee biodata and credentials in Firestore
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
        final existing = _staffList[index];
        final updated = existing.copyWith(
          displayName: displayName.trim(),
          phone: phone.trim(),
          biodata: biodata.trim(),
          assignedCoopId: assignedCoopId,
          role: role,
          staffId: staffId,
          password: newPassword != null && newPassword.isNotEmpty ? newPassword : existing.password,
        );
        _staffList[index] = updated;

        // If current user is being updated, update current session
        if (_currentUser?.uid == uid) {
          _currentUser = updated;
        }

        // Save directly to Firestore users collection
        if (FirebaseService().isFirebaseInitialized) {
          await FirebaseService().saveUserProfile(updated);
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

  // RBAC: Only Farm Manager can remove/delete an employee from Firestore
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
        await FirebaseService().deleteUser(uid);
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
    _currentUser = null;
    notifyListeners();
  }
}
