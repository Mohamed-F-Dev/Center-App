import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/auth_strings.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_user.dart';

/// Firebase Authentication + Firestore implementation for the mobile app.
///
/// Mirrors the website auth flow: sign in with email/password, then validate the
/// authoritative `users/{uid}` document (role, active flag, academy scope) and
/// enrich the session with the academy name/logo.
class FirebaseAuthDataSource {
  FirebaseAuthDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _authOverride = firebaseAuth,
       _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth {
    try {
      return _authOverride ?? FirebaseAuth.instance;
    } catch (_) {
      throw const AuthException(message: AuthStrings.authUnavailable);
    }
  }

  FirebaseFirestore get _firestore {
    try {
      return _firestoreOverride ?? FirebaseFirestore.instance;
    } catch (_) {
      throw const AuthException(message: AuthStrings.authUnavailable);
    }
  }

  /// Returns the stored session profile, or `null` when signed out / invalid.
  Future<AuthUser?> restoreSession() async {
    try {
      final FirebaseAuth auth = _auth;
      final User? authUser = auth.currentUser;
      if (authUser == null) return null;

      try {
        return await _loadProfile(authUser);
      } on AuthException {
        await auth.signOut().catchError((Object _) {});
        return null;
      }
    } catch (_) {
      return null;
    }
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
    required AuthRole expectedRole,
  }) async {
    final FirebaseAuth auth = _auth;
    final UserCredential credential = await auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final User? authUser = credential.user;
    if (authUser == null) {
      throw const AuthException(message: AuthStrings.profileMissing);
    }

    try {
      return await _loadProfile(authUser, expectedRole: expectedRole);
    } catch (_) {
      await auth.signOut().catchError((Object _) {});
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    final String normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) {
      throw const AuthException(message: AuthStrings.emailRequired);
    }
    await _auth.sendPasswordResetEmail(email: normalized);
  }

  Future<AuthUser> _loadProfile(User authUser, {AuthRole? expectedRole}) async {
    final FirebaseAuth auth = _auth;
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection('users')
        .doc(authUser.uid)
        .get();
    if (!snapshot.exists) {
      throw const AuthException(message: AuthStrings.profileMissing);
    }

    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    final String documentUid = _clean(data['uid']);
    if (documentUid != authUser.uid) {
      throw const AuthException(message: AuthStrings.profileMissing);
    }

    final AuthRole? role = AuthRole.fromFirestore(data['role']);
    if (role == null) {
      throw const AuthException(message: AuthStrings.roleNotAllowed);
    }
    if (data['isActive'] != true) {
      throw const AuthException(message: AuthStrings.accountDisabled);
    }

    final String academyId = _clean(data['academyId']);
    if (academyId.isEmpty) {
      throw const AuthException(message: AuthStrings.profileMissing);
    }

    if (expectedRole != null && role != expectedRole) {
      await auth.signOut().catchError((Object _) {});
      throw AuthException(
        message: expectedRole == AuthRole.teacher
            ? AuthStrings.teacherPortalOnly
            : AuthStrings.studentPortalOnly,
      );
    }

    String academyName = '';
    String academyLogoUrl = '';
    try {
      final DocumentSnapshot<Map<String, dynamic>> academySnapshot =
          await _firestore.collection('academies').doc(academyId).get();
      if (academySnapshot.exists) {
        final Map<String, dynamic> academy =
            academySnapshot.data() ?? <String, dynamic>{};
        academyName = _clean(academy['name']);
        academyLogoUrl = _clean(academy['logoUrl']);
      }
    } catch (_) {
      // Academy branding is optional and must never block sign-in.
    }

    final String documentEmail = _clean(data['email']);
    return AuthUser(
      uid: authUser.uid,
      name: _clean(data['name']),
      email: documentEmail.isNotEmpty
          ? documentEmail
          : (authUser.email ?? '').trim(),
      role: role,
      academyId: academyId,
      academyName: academyName,
      academyLogoUrl: academyLogoUrl,
      teacherId: _clean(data['teacherId']),
      studentId: _clean(data['studentId']),
      photoUrl: _clean(data['photoUrl']),
    );
  }

  static String _clean(Object? value) => value is String ? value.trim() : '';
}
