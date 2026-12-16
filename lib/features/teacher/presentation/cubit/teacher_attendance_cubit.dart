import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/error/error_mapper.dart';
import '../../data/models/teacher_models.dart';
import '../../data/repositories/teacher_repository.dart';

enum TeacherAttendanceRosterStatus { idle, loading, ready, saving }

/// Draft attendance for one lesson, including per-student notes.
class TeacherAttendanceState extends Equatable {
  const TeacherAttendanceState({
    this.status = TeacherAttendanceRosterStatus.idle,
    this.lessonId = '',
    this.roster = const <TeacherStudent>[],
    this.statuses = const <String, TeacherAttendanceStatus>{},
    this.notes = const <String, String>{},
    this.loadError,
    this.saveError,
    this.savedTick = 0,
  });

  final TeacherAttendanceRosterStatus status;
  final String lessonId;
  final List<TeacherStudent> roster;
  final Map<String, TeacherAttendanceStatus> statuses;
  final Map<String, String> notes;
  final String? loadError;
  final String? saveError;
  final int savedTick;

  bool get isLoading => status == TeacherAttendanceRosterStatus.loading;

  bool get isSaving => status == TeacherAttendanceRosterStatus.saving;

  bool get isReady => status == TeacherAttendanceRosterStatus.ready;

  int countOf(TeacherAttendanceStatus status) => statuses.values
      .where((TeacherAttendanceStatus value) => value == status)
      .length;

  int get markedCount => statuses.values
      .where(
        (TeacherAttendanceStatus value) =>
            value != TeacherAttendanceStatus.notRecorded,
      )
      .length;

  TeacherAttendanceState copyWith({
    TeacherAttendanceRosterStatus? status,
    String? lessonId,
    List<TeacherStudent>? roster,
    Map<String, TeacherAttendanceStatus>? statuses,
    Map<String, String>? notes,
    String? loadError,
    String? saveError,
    int? savedTick,
    bool clearLoadError = false,
    bool clearSaveError = false,
  }) {
    return TeacherAttendanceState(
      status: status ?? this.status,
      lessonId: lessonId ?? this.lessonId,
      roster: roster ?? this.roster,
      statuses: statuses ?? this.statuses,
      notes: notes ?? this.notes,
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      saveError: clearSaveError ? null : (saveError ?? this.saveError),
      savedTick: savedTick ?? this.savedTick,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    lessonId,
    roster,
    statuses,
    notes,
    loadError,
    saveError,
    savedTick,
  ];
}

/// Loads a lesson roster, tracks attendance drafts, and saves them.
class TeacherAttendanceCubit extends Cubit<TeacherAttendanceState> {
  TeacherAttendanceCubit(this._repository)
    : super(const TeacherAttendanceState());

  final TeacherRepository _repository;
  int _loadToken = 0;

  Future<void> load({
    required TeacherContext context,
    required TeacherLesson lesson,
  }) async {
    final int token = ++_loadToken;
    emit(
      TeacherAttendanceState(
        status: TeacherAttendanceRosterStatus.loading,
        lessonId: lesson.id,
      ),
    );
    try {
      final TeacherLessonRoster roster = await _repository.loadLessonRoster(
        context,
        lesson,
      );
      if (isClosed || token != _loadToken) return;

      final Map<String, TeacherAttendanceRecord> recordByStudent =
          <String, TeacherAttendanceRecord>{
            for (final TeacherAttendanceRecord record in roster.records)
              record.studentId: record,
          };
      final Map<String, TeacherAttendanceStatus> statuses =
          <String, TeacherAttendanceStatus>{};
      final Map<String, String> notes = <String, String>{};
      for (final TeacherStudent student in roster.students) {
        final TeacherAttendanceRecord? record = recordByStudent[student.id];
        statuses[student.id] =
            record?.status ?? TeacherAttendanceStatus.notRecorded;
        notes[student.id] = record?.notes ?? '';
      }

      emit(
        TeacherAttendanceState(
          status: TeacherAttendanceRosterStatus.ready,
          lessonId: lesson.id,
          roster: roster.students,
          statuses: statuses,
          notes: notes,
        ),
      );
    } catch (error) {
      if (isClosed || token != _loadToken) return;
      emit(
        TeacherAttendanceState(
          status: TeacherAttendanceRosterStatus.ready,
          lessonId: lesson.id,
          loadError: AppErrorMapper.messageOf(error),
        ),
      );
    }
  }

  void setStatus(String studentId, TeacherAttendanceStatus status) {
    if (!state.isReady) return;
    emit(
      state.copyWith(
        statuses: <String, TeacherAttendanceStatus>{
          ...state.statuses,
          studentId: status,
        },
        clearSaveError: true,
      ),
    );
  }

  void setStudentNote(String studentId, String note) {
    if (!state.isReady) return;
    emit(
      state.copyWith(
        notes: <String, String>{...state.notes, studentId: note.trim()},
        clearSaveError: true,
      ),
    );
  }

  void markAllPresent() {
    if (!state.isReady || state.roster.isEmpty) return;
    emit(
      state.copyWith(
        statuses: <String, TeacherAttendanceStatus>{
          for (final TeacherStudent student in state.roster)
            student.id: TeacherAttendanceStatus.present,
        },
        clearSaveError: true,
      ),
    );
  }

  Future<bool> save({
    required TeacherContext context,
    required TeacherLesson lesson,
    required String lessonNotes,
  }) async {
    if (state.isSaving || !state.isReady) return false;
    if (state.roster.isEmpty) {
      emit(state.copyWith(saveError: TeacherStrings.rosterEmptyTitle));
      return false;
    }

    emit(
      state.copyWith(
        status: TeacherAttendanceRosterStatus.saving,
        clearSaveError: true,
      ),
    );
    try {
      final List<TeacherAttendanceDraftRow> rows = state.roster
          .map(
            (TeacherStudent student) => TeacherAttendanceDraftRow(
              studentId: student.id,
              studentName: student.name,
              status:
                  state.statuses[student.id] ??
                  TeacherAttendanceStatus.notRecorded,
              notes: state.notes[student.id] ?? '',
            ),
          )
          .toList();
      await _repository.saveLessonAttendance(
        context: context,
        lesson: lesson,
        rows: rows,
        lessonNotes: lessonNotes,
      );
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: TeacherAttendanceRosterStatus.ready,
          savedTick: state.savedTick + 1,
          clearSaveError: true,
        ),
      );
      return true;
    } catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: TeacherAttendanceRosterStatus.ready,
          saveError: AppErrorMapper.messageOf(error),
        ),
      );
      return false;
    }
  }

  void clearSaveError() {
    if (state.saveError == null) return;
    emit(state.copyWith(clearSaveError: true));
  }
}
