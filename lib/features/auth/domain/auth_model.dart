enum UserRole {
  admin,
  officer;

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.officer:
        return 'Officer';
    }
  }
}

class UserProfile {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final DateTime? lastLogin;

  UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.lastLogin,
  });

  UserProfile copyWith({
    String? uid,
    String? email,
    String? name,
    UserRole? role,
    DateTime? lastLogin,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role.name,
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] == 'admin' ? UserRole.admin : UserRole.officer,
      lastLogin: map['lastLogin'] != null ? DateTime.tryParse(map['lastLogin']) : null,
    );
  }
}
