import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/auth_strings.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/app_preferences.dart';
import '../../data/models/auth_user.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Owns the mobile authentication session, sign-in, sign-out and password reset.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository, this._preferences) : super(const AuthState());

  final AuthRepository _repository;
  final AppPreferences _preferences;

  /// Restores an existing Firebase session and validates the profile role.
  Future<void> restoreSession() async {
    if (state.status == AuthStatus.checking ||
        state.status == AuthStatus.signingIn) {
      return;
    }

    emit(state.copyWith(status: AuthStatus.checking, clearError: true));
    try {
      final AuthUser? user = await _repository.restoreSession();
      if (isClosed) return;
      if (user == null) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            clearUser: true,
            clearError: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          errorMessage: AppErrorMapper.messageOf(error),
        ),
      );
    }
  }

  /// Signs in and validates the expected portal role (teacher / student).
  Future<bool> signIn({
    required AuthRole role,
    required String email,
    required String password,
  }) async {
    if (state.isSigningIn) return false;

    emit(
      state.copyWith(
        status: AuthStatus.signingIn,
        clearError: true,
        clearResetMessage: true,
        clearResetError: true,
      ),
    );

    try {
      final AuthUser user = await _repository.signIn(
        email: email,
        password: password,
        expectedRole: role,
      );
      if (isClosed) return false;
      await _rememberLogin(email: email.trim().toLowerCase(), role: role);
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
      return true;
    } catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          errorMessage: AppErrorMapper.messageOf(error),
        ),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    emit(state.copyWith(status: AuthStatus.signingOut, clearError: true));
    try {
      await _repository.signOut();
    } catch (_) {
      // Local session cleanup is best-effort; the UI still returns to login.
    }
    if (isClosed) return;
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Sends the Firebase password-reset email for the login form / sheet.
  Future<void> sendPasswordReset(String email) async {
    if (state.resetSending) return;
    emit(
      state.copyWith(
        resetSending: true,
        clearResetMessage: true,
        clearResetError: true,
      ),
    );
    try {
      await _repository.sendPasswordReset(email);
      if (isClosed) return;
      emit(
        state.copyWith(
          resetSending: false,
          resetMessage: AuthStrings.resetSent,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          resetSending: false,
          resetError: AppErrorMapper.messageOf(error),
        ),
      );
    }
  }

  void clearError() {
    if (state.errorMessage == null) return;
    emit(state.copyWith(clearError: true));
  }

  void clearResetFeedback() {
    if (state.resetMessage == null && state.resetError == null) return;
    emit(state.copyWith(clearResetMessage: true, clearResetError: true));
  }

  Future<void> _rememberLogin({
    required String email,
    required AuthRole role,
  }) async {
    try {
      await _preferences.setSavedLoginEmail(email);
      await _preferences.setSavedLoginRole(role.firestoreValue);
    } catch (_) {
      // Remembering the email is optional and must never block sign-in.
    }
  }
}
