import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../data/models/student_models.dart';
import '../../data/repositories/student_repository.dart';

enum StudentWorkspaceStatus { idle, loading, loaded, error }

class StudentWorkspaceState extends Equatable {
  const StudentWorkspaceState({
    this.status = StudentWorkspaceStatus.idle,
    this.workspace,
    this.errorMessage,
    this.refreshing = false,
  });

  final StudentWorkspaceStatus status;
  final StudentWorkspace? workspace;
  final String? errorMessage;
  final bool refreshing;

  bool get isLoading =>
      status == StudentWorkspaceStatus.loading ||
      status == StudentWorkspaceStatus.idle;

  StudentWorkspaceState copyWith({
    StudentWorkspaceStatus? status,
    StudentWorkspace? workspace,
    String? errorMessage,
    bool? refreshing,
    bool clearError = false,
  }) {
    return StudentWorkspaceState(
      status: status ?? this.status,
      workspace: workspace ?? this.workspace,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      refreshing: refreshing ?? this.refreshing,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    workspace,
    errorMessage,
    refreshing,
  ];
}

/// Loads and refreshes the parent/student workspace.
class StudentWorkspaceCubit extends Cubit<StudentWorkspaceState> {
  StudentWorkspaceCubit(this._repository)
    : super(const StudentWorkspaceState());

  final StudentRepository _repository;
  bool _loading = false;

  Future<void> load({bool silent = false}) async {
    if (_loading) return;
    _loading = true;

    if (silent && state.workspace != null) {
      emit(state.copyWith(refreshing: true, clearError: true));
    } else {
      emit(const StudentWorkspaceState(status: StudentWorkspaceStatus.loading));
    }

    try {
      final StudentWorkspace workspace = await _repository.loadWorkspace();
      if (isClosed) return;
      emit(
        StudentWorkspaceState(
          status: StudentWorkspaceStatus.loaded,
          workspace: workspace,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: state.workspace == null
              ? StudentWorkspaceStatus.error
              : StudentWorkspaceStatus.loaded,
          refreshing: false,
          errorMessage: AppErrorMapper.messageOf(error),
        ),
      );
    } finally {
      _loading = false;
    }
  }

  Future<void> refresh() => load(silent: true);
}
