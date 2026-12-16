import '../datasources/firebase_auth_data_source.dart';
import '../models/auth_user.dart';

/// Data boundary for the mobile authentication feature.
class AuthRepository {
  const AuthRepository(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  Future<AuthUser?> restoreSession() => _dataSource.restoreSession();

  Future<AuthUser> signIn({
    required String email,
    required String password,
    required AuthRole expectedRole,
  }) => _dataSource.signIn(
    email: email,
    password: password,
    expectedRole: expectedRole,
  );

  Future<void> signOut() => _dataSource.signOut();

  Future<void> sendPasswordReset(String email) =>
      _dataSource.sendPasswordReset(email);
}
