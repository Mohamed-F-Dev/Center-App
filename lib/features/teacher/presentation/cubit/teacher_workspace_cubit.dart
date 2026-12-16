import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../data/models/teacher_models.dart';
import '../../data/repositories/teacher_repository.dart';
import 'teacher_workspace_state.dart';

/// Loads and refreshes the teacher workspace and owns profile updates.
class TeacherWorkspaceCubit extends Cubit<TeacherWorkspaceState> {
  TeacherWorkspaceCubit(this._repository)
    : super(const TeacherWorkspaceState());

  final TeacherRepository _repository;
  bool _loading = false;

  /// Loads the workspace. Pass [silent] to refresh data in place without
  /// replacing the current screen with a loading state.
  Future<void> load({bool silent = false}) async {
    if (_loading) return;
    _loading = true;

    if (silent && state.workspace != null) {
      emit(
        state.copyWith(
          refreshing: true,
          clearError: true,
          clearProfileError: true,
        ),
      );
    } else {
      emit(const TeacherWorkspaceState(status: TeacherWorkspaceStatus.loading));
    }

    try {
      final TeacherWorkspace workspace = await _repository.loadWorkspace();
      if (isClosed) return;
      emit(
        TeacherWorkspaceState(
          status: TeacherWorkspaceStatus.loaded,
          workspace: workspace,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: state.workspace == null
              ? TeacherWorkspaceStatus.error
              : TeacherWorkspaceStatus.loaded,
          refreshing: false,
          errorMessage: AppErrorMapper.messageOf(error),
        ),
      );
    } finally {
      _loading = false;
    }
  }

  Future<void> refresh() => load(silent: true);

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String specialty,
    Uint8List? photoBytes,
    String? photoFileName,
    bool removePhoto = false,
  }) async {
    final TeacherWorkspace? workspace = state.workspace;
    if (workspace == null || state.savingProfile) return false;

    emit(state.copyWith(savingProfile: true, clearProfileError: true));
    try {
      final UpdatedTeacherProfile updated = await _repository
          .updateTeacherProfile(
            context: workspace.context,
            name: name,
            phone: phone,
            address: address,
            specialty: specialty,
            photoBytes: photoBytes,
            photoFileName: photoFileName,
            removePhoto: removePhoto,
          );
      if (isClosed) return false;
      final TeacherInfo teacher = workspace.teacher.copyWith(
        name: updated.name,
        phone: updated.phone,
        address: updated.address,
        specialty: updated.specialty,
        photoUrl: updated.photoUrl,
        photoPath: updated.photoPath,
      );
      emit(
        state.copyWith(
          workspace: TeacherWorkspace(
            context: workspace.context,
            teacher: teacher,
            academy: workspace.academy,
            groups: workspace.groups,
            students: workspace.students,
            lessons: workspace.lessons,
            blocked: workspace.blocked,
            blockedMessage: workspace.blockedMessage,
          ),
          savingProfile: false,
          profileSavedTick: state.profileSavedTick + 1,
          clearProfileError: true,
        ),
      );
      return true;
    } catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          savingProfile: false,
          profileError: AppErrorMapper.messageOf(error),
        ),
      );
      return false;
    }
  }

  void clearProfileFeedback() {
    if (state.profileError == null) return;
    emit(state.copyWith(clearProfileError: true));
  }
}
