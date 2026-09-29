import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isFarmManager => _currentUser?.isManager ?? false;
  bool get isCaretaker => _currentUser?.isCaretaker ?? false;

  AuthProvider() {
    // Default initial session as Farm Manager for immediate evaluation
    _currentUser = AppUser(
      uid: 'user_mgr_01',
      email: 'manager@dusksense.org',
      displayName: 'Ustaz Azman (Farm Director)',
      role: UserRole.farmManager,
      assignedCoopId: 'coop_alpha',
    );
  }

  Future<void> loginAsRole(UserRole role) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    if (role == UserRole.farmManager) {
      _currentUser = AppUser(
        uid: 'user_mgr_01',
        email: 'manager@dusksense.org',
        displayName: 'Ustaz Azman (Farm Director)',
        role: UserRole.farmManager,
        assignedCoopId: 'coop_alpha',
      );
    } else {
      _currentUser = AppUser(
        uid: 'user_care_02',
        email: 'caretaker@dusksense.org',
        displayName: 'Pak Raden (Head Caretaker)',
        role: UserRole.caretaker,
        assignedCoopId: 'coop_alpha',
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signInWithEmailPassword(String email, String password, UserRole role) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    _currentUser = AppUser(
      uid: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: email.split('@').first.toUpperCase(),
      role: role,
      assignedCoopId: 'coop_alpha',
    );

    _isLoading = false;
    notifyListeners();
  }

  void switchRole(UserRole newRole) {
    if (_currentUser == null) return;
    _currentUser = AppUser(
      uid: _currentUser!.uid,
      email: _currentUser!.email,
      displayName: newRole == UserRole.farmManager ? 'Farm Director (Admin)' : 'Caretaker Staff',
      role: newRole,
      assignedCoopId: _currentUser!.assignedCoopId,
    );
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
