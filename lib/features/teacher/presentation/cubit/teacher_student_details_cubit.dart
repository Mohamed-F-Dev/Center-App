import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../data/models/teacher_models.dart';
import '../../data/repositories/teacher_repository.dart';

enum TeacherStudentDetailsStatus { loading, ready, error }

/// Attendance history and follow-up notes for a single student.
class TeacherStudentDetailsState extends Equatable {
  const TeacherStudentDetailsState({
    this.status = TeacherStudentDetailsStatus.loading,
    this.history = const <TeacherAttendanceRecord>[],
    this.errorMessage,
    this.savingNote = false,
    this.noteError,
    this.noteSavedTick = 0,
  });

  final TeacherStudentDetailsStatus status;
  final List<TeacherAttendanceRecord> history;
  final String? errorMessage;
  final bool savingNote;
  final String? noteError;
  final int noteSavedTick;

  bool get isLoading => status == TeacherStudentDetailsStatus.loading;

  TeacherStudentDetailsState copyWith({
    TeacherStudentDetailsStatus? status,
    List<TeacherAttendanceRecord>? history,
    String? errorMessage,
    bool? savingNote,
    String? noteError,
    int? noteSavedTick,
    bool clearError = false,
    bool clearNoteError = false,
  }) {
    return TeacherStudentDetailsState(
      status: status ?? this.status,
      history: history ?? this.history,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      savingNote: savingNote ?? this.savingNote,
      noteError: clearNoteError ? null : (noteError ?? this.noteError),
      noteSavedTick: noteSavedTick ?? this.noteSavedTick,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    history,
    errorMessage,
    savingNote,
    noteError,
    noteSavedTick,
  ];
}

class TeacherStudentDetailsCubit extends Cubit<TeacherStudentDetailsState> {
  TeacherStudentDetailsCubit(this._repository)
    : super(const TeacherStudentDetailsState());

  final TeacherRepository _repository;
  TeacherContext? _context;
  String _studentId = '';
  Set<String> _lessonIds = <String>{};

  Future<void> load({
    required TeacherContext context,
    required String studentId,
    required Set<String> lessonIds,
  }) async {
    _context = context;
    _studentId = studentId;
    _lessonIds = lessonIds;
    emit(
      state.copyWith(
        status: TeacherStudentDetailsStatus.loading,
        clearError: true,
      ),
    );
    try {
      final List<TeacherAttendanceRecord> rows = await _repository
          .listStudentAttendance(
            context: context,
            studentId: studentId,
            teacherLessonIds: lessonIds,
          );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeacherStudentDetailsStatus.ready,
          history: rows,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeacherStudentDetailsStatus.error,
          errorMessage: AppErrorMapper.messageOf(error),
        ),
      );
    }
  }

  Future<bool> saveNote({
    required TeacherContext context,
    required TeacherLesson lesson,
    required TeacherStudent student,
    required String notes,
  }) async {
    if (state.savingNote) return false;
    emit(state.copyWith(savingNote: true, clearNoteError: true));
    try {
      await _repository.saveStudentFollowUpNote(
        context: context,
        lesson: lesson,
        student: student,
        notes: notes,
      );
      if (isClosed) return false;
      emit(
        state.copyWith(
          savingNote: false,
          noteSavedTick: state.noteSavedTick + 1,
          clearNoteError: true,
        ),
      );
      await _reloadHistorySilently();
      return true;
    } catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          savingNote: false,
          noteError: AppErrorMapper.messageOf(error),
        ),
      );
      return false;
    }
  }

  Future<void> retry() async {
    final TeacherContext? context = _context;
    if (context == null) return;
    await load(context: context, studentId: _studentId, lessonIds: _lessonIds);
  }

  Future<void> _reloadHistorySilently() async {
    final TeacherContext? context = _context;
    if (context == null) return;
    try {
      final List<TeacherAttendanceRecord> rows = await _repository
          .listStudentAttendance(
            context: context,
            studentId: _studentId,
            teacherLessonIds: _lessonIds,
          );
      if (isClosed) return;
      emit(state.copyWith(history: rows));
    } catch (_) {
      // The saved note feedback is more important than a silent refresh error.
    }
  }

  void clearNoteError() {
    if (state.noteError == null) return;
    emit(state.copyWith(clearNoteError: true));
  }
}
