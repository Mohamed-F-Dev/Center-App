import 'package:equatable/equatable.dart';

import '../../../../core/constants/auth_strings.dart';

/// Roles supported by the mobile Center App.
///
/// Parents and students share the same `student` account created by the
/// academy admin (generated login email + parent phone as password).
enum AuthRole {
  teacher('teacher', AuthStrings.teacherRole, AuthStrings.teacherHomeTitle),
  student('student', AuthStrings.studentRole, AuthStrings.studentHomeTitle);

  const AuthRole(this.firestoreValue, this.labelAr, this.homeTitle);

  final String firestoreValue;
  final String labelAr;
  final String homeTitle;

  static AuthRole? fromFirestore(Object? value) {
    final String raw = (value ?? '').toString().trim().toLowerCase();
    return switch (raw) {
      'teacher' => AuthRole.teacher,
      'student' || 'parent' => AuthRole.student,
      _ => null,
    };
  }

  static AuthRole? fromStored(Object? value) {
    final String raw = (value ?? '').toString().trim().toLowerCase();
    return switch (raw) {
      'teacher' => AuthRole.teacher,
      'student' => AuthRole.student,
      _ => null,
    };
  }
}

/// Sanitized authenticated profile used across the mobile app.
class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.academyId,
    this.academyName = '',
    this.academyLogoUrl = '',
    this.teacherId = '',
    this.studentId = '',
    this.photoUrl = '',
  });

  final String uid;
  final String name;
  final String email;
  final AuthRole role;
  final String academyId;
  final String academyName;
  final String academyLogoUrl;
  final String teacherId;
  final String studentId;
  final String photoUrl;

  String get displayName => name.trim().isNotEmpty
      ? name.trim()
      : (role == AuthRole.teacher
            ? AuthStrings.teacherRole
            : AuthStrings.studentRole);

  String get academyDisplayName =>
      academyName.trim().isNotEmpty ? academyName.trim() : academyId;

  @override
  List<Object?> get props => <Object?>[
    uid,
    name,
    email,
    role,
    academyId,
    academyName,
    academyLogoUrl,
    teacherId,
    studentId,
    photoUrl,
  ];
}
