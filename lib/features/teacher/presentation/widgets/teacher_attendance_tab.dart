import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../../../injection_container.dart';
import '../../data/models/teacher_models.dart';
import '../cubit/teacher_attendance_cubit.dart';
import '../cubit/teacher_workspace_cubit.dart';
import 'teacher_attendance_widgets.dart';
import 'teacher_ui.dart';

enum _LessonFilter { today, pending, all }

/// Attendance tab: pick a lesson, then record present/absent/late per student
/// and save the roster in one batch.
class TeacherAttendanceTab extends StatelessWidget {
  const TeacherAttendanceTab({
    super.key,
    required this.workspace,
    required this.lessonIdNotifier,
  });

  final TeacherWorkspace workspace;
  final ValueNotifier<String> lessonIdNotifier;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TeacherAttendanceCubit>(
      create: (BuildContext context) => sl<TeacherAttendanceCubit>(),
      child: _AttendanceView(
        workspace: workspace,
        lessonIdNotifier: lessonIdNotifier,
      ),
    );
  }
}

class _AttendanceView extends StatefulWidget {
  const _AttendanceView({
    required this.workspace,
    required this.lessonIdNotifier,
  });

  final TeacherWorkspace workspace;
  final ValueNotifier<String> lessonIdNotifier;

  @override
  State<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<_AttendanceView> {
  final TextEditingController _lessonSearchController = TextEditingController();
  final TextEditingController _rosterSearchController = TextEditingController();
  final TextEditingController _lessonNoteController = TextEditingController();
  final ValueNotifier<String> _lessonQuery = ValueNotifier<String>('');
  final ValueNotifier<String> _rosterQuery = ValueNotifier<String>('');
  final ValueNotifier<bool> _showLessonSearch = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _showRosterSearch = ValueNotifier<bool>(false);
  late final ValueNotifier<_LessonFilter> _filter;

  @override
  void initState() {
    super.initState();
    _filter = ValueNotifier<_LessonFilter>(_initialFilter());
    widget.lessonIdNotifier.addListener(_handleLessonRequest);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapSelection());
  }

  @override
  void didUpdateWidget(covariant _AttendanceView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.workspace, widget.workspace)) {
      final String selected = widget.lessonIdNotifier.value;
      if (_findLesson(selected) == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _ensurePreferredLesson();
        });
      }
    }
  }

  @override
  void dispose() {
    widget.lessonIdNotifier.removeListener(_handleLessonRequest);
    _lessonSearchController.dispose();
    _rosterSearchController.dispose();
    _lessonNoteController.dispose();
    _lessonQuery.dispose();
    _rosterQuery.dispose();
    _showLessonSearch.dispose();
    _showRosterSearch.dispose();
    _filter.dispose();
    super.dispose();
  }

  _LessonFilter _initialFilter() {
    final List<TeacherLesson> lessons = widget.workspace.lessons;
    final String today = TeacherFormatters.todayString();
    if (lessons.any((TeacherLesson lesson) => lesson.dateString == today)) {
      return _LessonFilter.today;
    }
    if (lessons.any(
      (TeacherLesson lesson) =>
          lesson.isEditable && !lesson.isAttendanceRecorded,
    )) {
      return _LessonFilter.pending;
    }
    return _LessonFilter.all;
  }

  TeacherLesson? _findLesson(String id) {
    if (id.isEmpty) return null;
    for (final TeacherLesson lesson in widget.workspace.lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  void _bootstrapSelection() {
    if (!mounted) return;
    if (_findLesson(widget.lessonIdNotifier.value) != null) {
      _handleLessonRequest();
    } else {
      _ensurePreferredLesson();
    }
  }

  void _ensurePreferredLesson() {
    final List<TeacherLesson> lessons = widget.workspace.lessons;
    if (lessons.isEmpty) return;
    final String today = TeacherFormatters.todayString();
    TeacherLesson? preferred;
    for (final TeacherLesson lesson in lessons) {
      if (lesson.dateString == today && lesson.isEditable) {
        preferred = lesson;
        break;
      }
    }
    preferred ??= _firstLesson(
      lessons,
      (TeacherLesson lesson) => lesson.dateString == today,
    );
    preferred ??= _firstLesson(
      lessons,
      (TeacherLesson lesson) => lesson.dateString.compareTo(today) >= 0,
    );
    preferred ??= lessons.first;
    widget.lessonIdNotifier.value = preferred.id;
  }

  TeacherLesson? _firstLesson(
    List<TeacherLesson> lessons,
    bool Function(TeacherLesson lesson) test,
  ) {
    for (final TeacherLesson lesson in lessons) {
      if (test(lesson)) return lesson;
    }
    return null;
  }

  void _handleLessonRequest() {
    if (!mounted) return;
    final String id = widget.lessonIdNotifier.value;
    final TeacherLesson? lesson = _findLesson(id);
    if (lesson == null) return;
    final TeacherAttendanceCubit cubit = context.read<TeacherAttendanceCubit>();
    if (cubit.state.isSaving) {
      // Avoid switching lessons while the current roster is being saved.
      widget.lessonIdNotifier.value = cubit.state.lessonId;
      return;
    }
    if (cubit.state.lessonId == lesson.id && cubit.state.loadError == null) {
      return;
    }
    _rosterSearchController.clear();
    _rosterQuery.value = '';
    _showRosterSearch.value = false;
    _lessonNoteController.text = lesson.notes;
    cubit.load(context: widget.workspace.context, lesson: lesson);
  }

  void _toggleLessonSearch() {
    final bool next = !_showLessonSearch.value;
    _showLessonSearch.value = next;
    if (!next) {
      _lessonSearchController.clear();
      _lessonQuery.value = '';
    }
  }

  void _toggleRosterSearch() {
    final bool next = !_showRosterSearch.value;
    _showRosterSearch.value = next;
    if (!next) {
      _rosterSearchController.clear();
      _rosterQuery.value = '';
    }
  }

  void _saveLesson(TeacherLesson lesson) {
    FocusScope.of(context).unfocus();
    context.read<TeacherAttendanceCubit>().save(
      context: widget.workspace.context,
      lesson: lesson,
      lessonNotes: _lessonNoteController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeacherAttendanceCubit, TeacherAttendanceState>(
      listenWhen: (
        TeacherAttendanceState previous,
        TeacherAttendanceState current,
      ) => current.saveError != null || current.savedTick != previous.savedTick,
      listener: (BuildContext context, TeacherAttendanceState state) {
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        if (state.saveError != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.saveError!)));
          context.read<TeacherAttendanceCubit>().clearSaveError();
          return;
        }
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text(TeacherStrings.attendanceSaved)),
          );
        context.read<TeacherWorkspaceCubit>().refresh();
      },
      builder: (BuildContext context, TeacherAttendanceState state) {
        final List<TeacherLesson> lessons = widget.workspace.lessons;
        if (lessons.isEmpty) {
          return const TeacherEmptyState(
            icon: Icons.event_busy_rounded,
            title: TeacherStrings.noLessons,
            message: TeacherStrings.noLessonsMessage,
          );
        }
        final String selectedId = widget.lessonIdNotifier.value;
        final TeacherLesson? selectedLesson = _findLesson(selectedId);

        return Column(
          children: <Widget>[
            _buildHeaderFilters(),
            _buildLessonStrip(lessons, selectedId),
            const SizedBox(height: 8),
            Expanded(
              child: selectedLesson == null
                  ? const TeacherEmptyState(
                      icon: Icons.touch_app_rounded,
                      title: TeacherStrings.selectLesson,
                      message: TeacherStrings.selectLessonHint,
                    )
                  : _LessonRosterPanel(
                      workspace: widget.workspace,
                      lesson: selectedLesson,
                      state: state,
                      lessonNoteController: _lessonNoteController,
                      rosterSearchController: _rosterSearchController,
                      rosterQuery: _rosterQuery,
                      showRosterSearch: _showRosterSearch,
                      onToggleRosterSearch: _toggleRosterSearch,
                      onSave: () => _saveLesson(selectedLesson),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeaderFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ValueListenableBuilder<_LessonFilter>(
                    valueListenable: _filter,
                    builder:
                        (
                          BuildContext context,
                          _LessonFilter filter,
                          Widget? _,
                        ) {
                          return ListView(
                            scrollDirection: Axis.horizontal,
                            children: <Widget>[
                              TeacherChip(
                                label: TeacherStrings.filterToday,
                                selected: filter == _LessonFilter.today,
                                onTap: () =>
                                    _filter.value = _LessonFilter.today,
                              ),
                              const SizedBox(width: 6),
                              TeacherChip(
                                label: TeacherStrings.filterPending,
                                selected: filter == _LessonFilter.pending,
                                onTap: () =>
                                    _filter.value = _LessonFilter.pending,
                              ),
                              const SizedBox(width: 6),
                              TeacherChip(
                                label: TeacherStrings.filterAll,
                                selected: filter == _LessonFilter.all,
                                onTap: () => _filter.value = _LessonFilter.all,
                              ),
                            ],
                          );
                        },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              ValueListenableBuilder<bool>(
                valueListenable: _showLessonSearch,
                builder: (BuildContext context, bool open, Widget? _) {
                  return _CompactIconToggle(
                    icon: open ? Icons.close_rounded : Icons.search_rounded,
                    tooltip: TeacherStrings.searchList,
                    active: open,
                    onTap: _toggleLessonSearch,
                  );
                },
              ),
            ],
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _showLessonSearch,
            builder: (BuildContext context, bool open, Widget? _) {
              if (!open) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TeacherSearchField(
                  controller: _lessonSearchController,
                  hint: TeacherStrings.searchLessonHint,
                  onChanged: (String value) =>
                      _lessonQuery.value = value.trim().toLowerCase(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLessonStrip(List<TeacherLesson> lessons, String selectedId) {
    return ValueListenableBuilder<_LessonFilter>(
      valueListenable: _filter,
      builder: (BuildContext context, _LessonFilter filter, Widget? _) {
        return ValueListenableBuilder<String>(
          valueListenable: _lessonQuery,
          builder: (BuildContext context, String query, Widget? _) {
            final String today = TeacherFormatters.todayString();
            final List<TeacherLesson> filtered =
                lessons.where((TeacherLesson lesson) {
                  if (filter == _LessonFilter.today &&
                      lesson.dateString != today) {
                    return false;
                  }
                  if (filter == _LessonFilter.pending &&
                      (!lesson.isEditable || lesson.isAttendanceRecorded)) {
                    return false;
                  }
                  if (query.isNotEmpty) {
                    final String text = '${lesson.groupName} ${lesson.subject}'
                        .toLowerCase();
                    if (!text.contains(query)) return false;
                  }
                  return true;
                }).toList()..sort((TeacherLesson a, TeacherLesson b) {
                  final int byDate = b.dateString.compareTo(a.dateString);
                  if (byDate != 0) return byDate;
                  return b.startTime.compareTo(a.startTime);
                });

            if (filtered.isEmpty) {
              return const SizedBox(
                height: 62,
                child: Center(
                  child: Text(
                    TeacherStrings.noMatchingLessons,
                    style: TeacherText.caption,
                  ),
                ),
              );
            }

            return SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filtered.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  final TeacherLesson lesson = filtered[index];
                  return AttendanceLessonStripCard(
                    lesson: lesson,
                    selected: lesson.id == selectedId,
                    onTap: () => widget.lessonIdNotifier.value = lesson.id,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _LessonRosterPanel extends StatelessWidget {
  const _LessonRosterPanel({
    required this.workspace,
    required this.lesson,
    required this.state,
    required this.lessonNoteController,
    required this.rosterSearchController,
    required this.rosterQuery,
    required this.showRosterSearch,
    required this.onToggleRosterSearch,
    required this.onSave,
  });

  final TeacherWorkspace workspace;
  final TeacherLesson lesson;
  final TeacherAttendanceState state;
  final TextEditingController lessonNoteController;
  final TextEditingController rosterSearchController;
  final ValueNotifier<String> rosterQuery;
  final ValueNotifier<bool> showRosterSearch;
  final VoidCallback onToggleRosterSearch;
  final VoidCallback onSave;

  bool get _editable => lesson.isEditable;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: rosterQuery,
            builder: (BuildContext context, String query, Widget? _) {
              return ValueListenableBuilder<bool>(
                valueListenable: showRosterSearch,
                builder: (BuildContext context, bool searchOpen, Widget? _) {
                  return CustomScrollView(
                    slivers: _buildSlivers(context, query, searchOpen),
                  );
                },
              );
            },
          ),
        ),
        if (_editable &&
            !state.isLoading &&
            state.loadError == null &&
            state.roster.isNotEmpty)
          _AttendanceSaveBar(
            state: state,
            enabled:
                !state.isSaving &&
                state.roster.isNotEmpty &&
                state.markedCount > 0,
            onSave: onSave,
          ),
      ],
    );
  }

  List<Widget> _buildSlivers(
    BuildContext context,
    String query,
    bool searchOpen,
  ) {
    final TeacherAttendanceCubit cubit = context.read<TeacherAttendanceCubit>();
    final List<TeacherStudent> visibleRoster = query.isEmpty
        ? state.roster
        : state.roster.where((TeacherStudent student) {
            final String text =
                '${student.name} ${student.studentNumber} ${student.phone}'
                    .toLowerCase();
            return text.contains(query);
          }).toList();
    final bool editable = _editable && !state.isSaving;

    return <Widget>[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: _RosterHeaderCard(
            lesson: lesson,
            rosterCount: state.roster.length,
            showSearchToggle:
                !state.isLoading &&
                state.loadError == null &&
                state.roster.isNotEmpty,
            searchOpen: searchOpen,
            onToggleSearch: onToggleRosterSearch,
            onAllPresent:
                state.isLoading || state.isSaving || state.roster.isEmpty
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    cubit.markAllPresent();
                  },
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: ValueListenableBuilder<bool>(
          valueListenable: showRosterSearch,
          builder: (BuildContext context, bool open, Widget? _) {
            if (!open || state.isLoading || state.loadError != null) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TeacherSearchField(
                controller: rosterSearchController,
                hint: TeacherStrings.searchStudentHint,
                onChanged: (String value) =>
                    rosterQuery.value = value.trim().toLowerCase(),
              ),
            );
          },
        ),
      ),
      if (state.isLoading)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: TeacherLoadingView(label: TeacherStrings.loadingRoster),
        )
      else if (state.loadError != null)
        SliverFillRemaining(
          hasScrollBody: false,
          child: TeacherEmptyState(
            icon: Icons.cloud_off_rounded,
            title: TeacherStrings.rosterLoadFailed,
            message: state.loadError!,
            actionLabel: TeacherStrings.retryRoster,
            onAction: () =>
                cubit.load(context: workspace.context, lesson: lesson),
          ),
        )
      else if (state.roster.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: TeacherEmptyState(
            icon: Icons.people_outline_rounded,
            title: TeacherStrings.rosterEmptyTitle,
            message: TeacherStrings.rosterEmptyMessage,
          ),
        )
      else if (visibleRoster.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: TeacherEmptyState(
            icon: Icons.search_off_rounded,
            title: TeacherStrings.noResults,
            message: TeacherStrings.noResultsMessage,
          ),
        )
      else ...<Widget>[
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: visibleRoster.length,
            itemBuilder: (BuildContext context, int index) {
              final TeacherStudent student = visibleRoster[index];
              final TeacherAttendanceStatus status =
                  state.statuses[student.id] ??
                  TeacherAttendanceStatus.notRecorded;
              final String note = state.notes[student.id] ?? '';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AttendanceRosterTile(
                  student: student,
                  status: status,
                  note: note,
                  enabled: editable,
                  onStatusChanged: (TeacherAttendanceStatus value) =>
                      cubit.setStatus(student.id, value),
                  onEditNote: () {
                    if (!editable) return;
                    FocusScope.of(context).unfocus();
                    openStudentNoteSheet(
                      context,
                      studentName: student.name,
                      initialNote: note,
                      onSave: (String value) =>
                          cubit.setStudentNote(student.id, value),
                    );
                  },
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  TeacherStrings.lessonNoteLabel,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.body,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: lessonNoteController,
                  enabled: editable,
                  maxLines: 2,
                  minLines: 1,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ink,
                    height: 1.55,
                  ),
                  cursorColor: AppColors.primary,
                  decoration: teacherInputDecoration(
                    hint: TeacherStrings.lessonNoteHint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ];
  }
}

class _RosterHeaderCard extends StatelessWidget {
  const _RosterHeaderCard({
    required this.lesson,
    required this.rosterCount,
    required this.showSearchToggle,
    required this.searchOpen,
    required this.onToggleSearch,
    required this.onAllPresent,
  });

  final TeacherLesson lesson;
  final int rosterCount;
  final bool showSearchToggle;
  final bool searchOpen;
  final VoidCallback onToggleSearch;
  final VoidCallback? onAllPresent;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      TeacherFormatters.formatDate(lesson.dateString),
      TeacherFormatters.formatTimeRange(lesson.startTime, lesson.endTime),
      if (lesson.location.trim().isNotEmpty) lesson.location.trim(),
    ].join(' • ');

    return TeacherCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      lesson.groupDisplayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TeacherText.section,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TeacherText.small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              LessonStatusChip(status: lesson.status),
              if (showSearchToggle) ...<Widget>[
                const SizedBox(width: 6),
                _CompactIconToggle(
                  icon: searchOpen ? Icons.close_rounded : Icons.search_rounded,
                  tooltip: TeacherStrings.searchList,
                  active: searchOpen,
                  onTap: onToggleSearch,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (!lesson.isEditable)
            _LockedNotice(lesson: lesson)
          else
            Row(
              children: <Widget>[
                _SmallActionButton(
                  icon: Icons.done_all_rounded,
                  label: TeacherStrings.allPresent,
                  onTap: onAllPresent,
                ),
                const Spacer(),
                Text(
                  '$rosterCount ${TeacherStrings.studentsCountSuffix}',
                  style: TeacherText.small,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LockedNotice extends StatelessWidget {
  const _LockedNotice({required this.lesson});

  final TeacherLesson lesson;

  @override
  Widget build(BuildContext context) {
    final bool completed = lesson.status == TeacherLessonStatus.completed;
    final Color fg = completed
        ? TeacherTones.successFg
        : TeacherTones.warningFg;
    final Color bg = completed
        ? TeacherTones.successBg
        : TeacherTones.warningBg;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            completed ? Icons.task_alt_rounded : Icons.lock_clock_outlined,
            size: 15,
            color: fg,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              completed
                  ? TeacherStrings.attendanceLockedCompleted
                  : TeacherStrings.attendanceLocked,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceSaveBar extends StatelessWidget {
  const _AttendanceSaveBar({
    required this.state,
    required this.enabled,
    required this.onSave,
  });

  final TeacherAttendanceState state;
  final bool enabled;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final int present = state.countOf(TeacherAttendanceStatus.present);
    final int absent = state.countOf(TeacherAttendanceStatus.absent);
    final int late = state.countOf(TeacherAttendanceStatus.late);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${TeacherStrings.statusPresent} $present'
                      ' • ${TeacherStrings.statusAbsent} $absent'
                      ' • ${TeacherStrings.statusLate} $late',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.markedCount == 0
                          ? TeacherStrings.markOneStudent
                          : TeacherStrings.closingLessonHint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: state.markedCount == 0
                            ? TeacherTones.warningFg
                            : AppColors.muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 42,
                child: FilledButton.icon(
                  onPressed: enabled ? onSave : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: state.isSaving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded, size: 16),
                  label: Text(
                    state.isSaving
                        ? TeacherStrings.saving
                        : TeacherStrings.saveAttendance,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallActionButton extends StatelessWidget {
  const _SmallActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return Material(
      color: enabled ? AppColors.primarySoft : AppColors.scaffold,
      borderRadius: BorderRadius.circular(99),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 14,
                color: enabled ? AppColors.primaryDark : AppColors.subtle,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: enabled ? AppColors.primaryDark : AppColors.subtle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactIconToggle extends StatelessWidget {
  const _CompactIconToggle({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? AppColors.primarySoft : AppColors.surface,
        shape: CircleBorder(
          side: BorderSide(
            color: active ? AppColors.primary : AppColors.borderSoft,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              icon,
              size: 17,
              color: active ? AppColors.primary : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
