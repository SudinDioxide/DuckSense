enum UserRole {
  farmManager,
  caretaker,
}

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final UserRole role;
  final String? assignedCoopId;
  final String? photoUrl;

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.assignedCoopId,
    this.photoUrl,
  });

  bool get isManager => role == UserRole.farmManager;
  bool get isCaretaker => role == UserRole.caretaker;

  String get roleDisplayName => isManager ? 'Farm Manager' : 'Caretaker';

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    final roleStr = map['role'] as String? ?? 'caretaker';
    return AppUser(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: map['display_name'] as String? ?? 'User',
      role: roleStr == 'farm_manager' ? UserRole.farmManager : UserRole.caretaker,
      assignedCoopId: map['assigned_coop_id'] as String? ?? 'coop_alpha',
      photoUrl: map['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'display_name': displayName,
      'role': role == UserRole.farmManager ? 'farm_manager' : 'caretaker',
      'assigned_coop_id': assignedCoopId ?? 'coop_alpha',
      'photo_url': photoUrl,
    };
  }
}
