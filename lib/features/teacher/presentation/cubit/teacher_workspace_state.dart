import 'package:equatable/equatable.dart';

import '../../data/models/teacher_models.dart';

enum TeacherWorkspaceStatus { idle, loading, loaded, error }

/// State of the shared teacher workspace (teacher, academy, groups, students,
/// lessons) plus profile editing feedback.
class TeacherWorkspaceState extends Equatable {
  const TeacherWorkspaceState({
    this.status = TeacherWorkspaceStatus.idle,
    this.workspace,
    this.errorMessage,
    this.refreshing = false,
    this.savingProfile = false,
    this.profileError,
    this.profileSavedTick = 0,
  });

  final TeacherWorkspaceStatus status;
  final TeacherWorkspace? workspace;
  final String? errorMessage;
  final bool refreshing;
  final bool savingProfile;
  final String? profileError;
  final int profileSavedTick;

  bool get isLoading =>
      status == TeacherWorkspaceStatus.loading ||
      status == TeacherWorkspaceStatus.idle;

  bool get hasError => status == TeacherWorkspaceStatus.error;

  TeacherWorkspaceState copyWith({
    TeacherWorkspaceStatus? status,
    TeacherWorkspace? workspace,
    String? errorMessage,
    bool? refreshing,
    bool? savingProfile,
    String? profileError,
    int? profileSavedTick,
    bool clearError = false,
    bool clearProfileError = false,
  }) {
    return TeacherWorkspaceState(
      status: status ?? this.status,
      workspace: workspace ?? this.workspace,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      refreshing: refreshing ?? this.refreshing,
      savingProfile: savingProfile ?? this.savingProfile,
      profileError: clearProfileError
          ? null
          : (profileError ?? this.profileError),
      profileSavedTick: profileSavedTick ?? this.profileSavedTick,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    workspace,
    errorMessage,
    refreshing,
    savingProfile,
    profileError,
    profileSavedTick,
  ];
}
