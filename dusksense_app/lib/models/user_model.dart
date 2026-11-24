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
  final String? phone;
  final String? biodata;
  final String? staffId;
  final String? password;
  final DateTime? createdAt;

  String? get initialPassword => password;

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.assignedCoopId,
    this.photoUrl,
    this.phone,
    this.biodata,
    this.staffId,
    this.password,
    String? initialPassword,
    this.createdAt,
  });

  bool get isManager => role == UserRole.farmManager;
  bool get isCaretaker => role == UserRole.caretaker;

  String get roleDisplayName => isManager ? 'Farm Manager' : 'Caretaker';

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    final roleStr = map['role'] as String? ?? 'caretaker';
    DateTime? created;
    if (map['created_at'] != null) {
      created = DateTime.tryParse(map['created_at'].toString());
    }

    return AppUser(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: map['display_name'] as String? ?? 'User',
      role: roleStr == 'farm_manager' ? UserRole.farmManager : UserRole.caretaker,
      assignedCoopId: map['assigned_coop_id'] as String? ?? 'coop_alpha',
      photoUrl: map['photo_url'] as String?,
      phone: map['phone'] as String? ?? '',
      biodata: map['biodata'] as String? ?? map['notes'] as String? ?? '',
      staffId: map['staff_id'] as String? ?? 'DS-STF',
      password: (map['password'] ?? map['initial_password']) as String? ?? 'dusksense2026',
      createdAt: created,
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
      'phone': phone,
      'biodata': biodata,
      'staff_id': staffId,
      'password': password ?? 'dusksense2026',
      'initial_password': password ?? 'dusksense2026',
      'created_at': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  AppUser copyWith({
    String? displayName,
    String? email,
    UserRole? role,
    String? assignedCoopId,
    String? photoUrl,
    String? phone,
    String? biodata,
    String? staffId,
    String? password,
    String? initialPassword,
  }) {
    return AppUser(
      uid: uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      assignedCoopId: assignedCoopId ?? this.assignedCoopId,
      photoUrl: photoUrl ?? this.photoUrl,
      phone: phone ?? this.phone,
      biodata: biodata ?? this.biodata,
      staffId: staffId ?? this.staffId,
      password: password ?? initialPassword ?? this.password,
      createdAt: createdAt,
    );
  }
}
