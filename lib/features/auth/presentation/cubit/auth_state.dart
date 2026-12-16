import 'package:equatable/equatable.dart';

import '../../data/models/auth_user.dart';

enum AuthStatus {
  idle,
  checking,
  signingIn,
  authenticated,
  unauthenticated,
  signingOut,
}

/// Immutable state for the mobile authentication flow.
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.idle,
    this.user,
    this.errorMessage,
    this.resetSending = false,
    this.resetMessage,
    this.resetError,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;
  final bool resetSending;
  final String? resetMessage;
  final String? resetError;

  bool get isChecking =>
      status == AuthStatus.checking || status == AuthStatus.idle;

  bool get isSigningIn => status == AuthStatus.signingIn;

  bool get isSigningOut => status == AuthStatus.signingOut;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  bool get isUnauthenticated => status == AuthStatus.unauthenticated;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? errorMessage,
    bool? resetSending,
    String? resetMessage,
    String? resetError,
    bool clearUser = false,
    bool clearError = false,
    bool clearResetMessage = false,
    bool clearResetError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      resetSending: resetSending ?? this.resetSending,
      resetMessage: clearResetMessage
          ? null
          : (resetMessage ?? this.resetMessage),
      resetError: clearResetError ? null : (resetError ?? this.resetError),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    user,
    errorMessage,
    resetSending,
    resetMessage,
    resetError,
  ];
}
