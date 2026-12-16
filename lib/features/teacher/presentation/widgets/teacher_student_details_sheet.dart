import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../../../injection_container.dart';
import '../../data/models/teacher_models.dart';
import '../cubit/teacher_student_details_cubit.dart';
import 'teacher_ui.dart';

/// Opens the compact student details sheet with attendance stats, follow-up
/// notes and attendance history.
Future<void> showTeacherStudentDetailsSheet(
  BuildContext context, {
  required TeacherWorkspace workspace,
  required TeacherStudent student,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext _) {
      return BlocProvider<TeacherStudentDetailsCubit>(
        create: (BuildContext _) => sl<TeacherStudentDetailsCubit>()
          ..load(
            context: workspace.context,
            studentId: student.id,
            lessonIds: workspace.lessons
                .map((TeacherLesson lesson) => lesson.id)
                .toSet(),
          ),
        child: TeacherStudentDetailsSheet(
          workspace: workspace,
          student: student,
        ),
      );
    },
  );
}

class TeacherStudentDetailsSheet extends StatefulWidget {
  const TeacherStudentDetailsSheet({
    super.key,
    required this.workspace,
    required this.student,
  });

  final TeacherWorkspace workspace;
  final TeacherStudent student;

  @override
  State<TeacherStudentDetailsSheet> createState() =>
      _TeacherStudentDetailsSheetState();
}

class _TeacherStudentDetailsSheetState
    extends State<TeacherStudentDetailsSheet> {
  late final ValueNotifier<String> _selectedLessonId;
  late final TextEditingController _noteController;
  late final List<TeacherLesson> _editableLessons;

  @override
  void initState() {
    super.initState();
    final String today = TeacherFormatters.todayString();
    final List<TeacherLesson> editable =
        widget.workspace.lessons
            .where(
              (TeacherLesson lesson) =>
                  widget.student.groupIds.contains(lesson.groupId) &&
                  lesson.isEditable,
            )
            .toList()
          ..sort((TeacherLesson a, TeacherLesson b) {
            final int byDate = a.dateString.compareTo(b.dateString);
            if (byDate != 0) return byDate;
            return a.startTime.compareTo(b.startTime);
          });
    _editableLessons = editable;
    String preferredId = '';
    for (final TeacherLesson lesson in editable) {
      if (lesson.dateString.compareTo(today) >= 0) {
        preferredId = lesson.id;
        break;
      }
    }
    if (preferredId.isEmpty && editable.isNotEmpty) {
      preferredId = editable.first.id;
    }
    _selectedLessonId = ValueNotifier<String>(preferredId);
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _selectedLessonId.dispose();
    _noteController.dispose();
    super.dispose();
  }

  TeacherLesson? get _selectedLesson {
    final String id = _selectedLessonId.value;
    for (final TeacherLesson lesson in _editableLessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  void _syncNoteFromHistory(TeacherStudentDetailsState state) {
    String note = '';
    final String id = _selectedLessonId.value;
    for (final TeacherAttendanceRecord record in state.history) {
      if (record.lessonId == id) {
        note = record.notes;
        break;
      }
    }
    if (_noteController.text != note) {
      _noteController.text = note;
    }
  }

  void _selectLesson(String? value) {
    if (value == null || value == _selectedLessonId.value) return;
    _selectedLessonId.value = value;
    _syncNoteFromHistory(context.read<TeacherStudentDetailsCubit>().state);
  }

  void _saveNote() {
    final TeacherLesson? lesson = _selectedLesson;
    if (lesson == null) return;
    FocusScope.of(context).unfocus();
    context.read<TeacherStudentDetailsCubit>().saveNote(
      context: widget.workspace.context,
      lesson: lesson,
      student: widget.student,
      notes: _noteController.text,
    );
  }

  Future<void> _callGuardian(String phone) async {
    final String cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return;
    bool launched = false;
    try {
      launched = await launchUrl(
        Uri(scheme: 'tel', path: cleaned),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      launched = false;
    }
    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text(TeacherStrings.callFailed)),
        );
    }
  }

  TeacherAttendanceStatus _statusFor(
    String lessonId,
    List<TeacherAttendanceRecord> history,
  ) {
    for (final TeacherAttendanceRecord record in history) {
      if (record.lessonId == lessonId) return record.status;
    }
    return TeacherAttendanceStatus.notRecorded;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeacherStudentDetailsCubit, TeacherStudentDetailsState>(
      listenWhen:
          (
            TeacherStudentDetailsState previous,
            TeacherStudentDetailsState current,
          ) =>
              current.noteError != null ||
              current.noteSavedTick != previous.noteSavedTick,
      listener: (BuildContext context, TeacherStudentDetailsState state) {
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        if (state.noteError != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.noteError!)));
          context.read<TeacherStudentDetailsCubit>().clearNoteError();
          return;
        }
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text(TeacherStrings.noteSaved)),
          );
      },
      builder: (BuildContext context, TeacherStudentDetailsState state) {
        return BlocListener<
          TeacherStudentDetailsCubit,
          TeacherStudentDetailsState
        >(
          listenWhen: (
            TeacherStudentDetailsState previous,
            TeacherStudentDetailsState current,
          ) => previous.history != current.history,
          listener: (BuildContext context, TeacherStudentDetailsState current) {
            _syncNoteFromHistory(current);
          },
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.9,
            minChildSize: 0.55,
            maxChildSize: 0.96,
            builder: (BuildContext context, ScrollController scrollController) {
              return DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.scaffold,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: CustomScrollView(
                    controller: scrollController,
                    slivers: _buildSlivers(context, state),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _buildSlivers(
    BuildContext context,
    TeacherStudentDetailsState state,
  ) {
    final TeacherStudent student = widget.student;
    final List<TeacherAttendanceRecord> recorded = state.history
        .where(
          (TeacherAttendanceRecord record) =>
              record.status != TeacherAttendanceStatus.notRecorded,
        )
        .toList();
    final int present = recorded
        .where(
          (TeacherAttendanceRecord record) =>
              record.status == TeacherAttendanceStatus.present,
        )
        .length;
    final int absent = recorded
        .where(
          (TeacherAttendanceRecord record) =>
              record.status == TeacherAttendanceStatus.absent,
        )
        .length;
    final int late = recorded
        .where(
          (TeacherAttendanceRecord record) =>
              record.status == TeacherAttendanceStatus.late,
        )
        .length;
    final int rate = recorded.isEmpty
        ? 0
        : ((present / recorded.length) * 100).round();
    final String groupNames = widget.workspace.groupNamesOf(student);
    final String meta = <String>[
      if (student.studentNumber.trim().isNotEmpty) student.studentNumber.trim(),
      if (student.phone.trim().isNotEmpty) student.phone.trim(),
    ].join(' • ');

    return <Widget>[
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 8, bottom: 6),
          child: Center(child: _SheetHandle()),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TeacherAvatar(name: student.name, size: 46),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      student.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.35,
                      ),
                    ),
                    if (meta.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TeacherText.caption,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: <Widget>[
                        if (groupNames.isNotEmpty)
                          TeacherBadge(
                            label: groupNames,
                            foreground: TeacherTones.infoFg,
                            background: TeacherTones.infoBg,
                          ),
                        StudentStatusChip(status: student.status),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: TeacherStrings.close,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 19),
                color: AppColors.muted,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              ),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _MiniStat(
                  label: TeacherStrings.attendanceRate,
                  value: recorded.isEmpty ? '—' : '$rate%',
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MiniStat(
                  label: TeacherStrings.statusPresent,
                  value: '$present',
                  color: TeacherTones.successFg,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MiniStat(
                  label: TeacherStrings.statusAbsent,
                  value: '$absent',
                  color: TeacherTones.dangerFg,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MiniStat(
                  label: TeacherStrings.statusLate,
                  value: '$late',
                  color: TeacherTones.warningFg,
                ),
              ),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: TeacherCard(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: Column(
              children: <Widget>[
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: TeacherStrings.guardian,
                  value: student.guardian.trim().isEmpty
                      ? '—'
                      : student.guardian.trim(),
                ),
                const Divider(height: 12),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: TeacherStrings.guardianPhone,
                  value: student.guardianPhone.trim().isEmpty
                      ? '—'
                      : student.guardianPhone.trim(),
                  ltr: true,
                  trailing: student.guardianPhone.trim().isEmpty
                      ? null
                      : IconButton(
                          tooltip: TeacherStrings.callGuardian,
                          onPressed: () => _callGuardian(student.guardianPhone),
                          icon: const Icon(Icons.call_outlined, size: 17),
                          color: AppColors.primary,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                        ),
                ),
                const Divider(height: 12),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: TeacherStrings.studentAddress,
                  value: student.address.trim().isEmpty
                      ? '—'
                      : student.address.trim(),
                ),
              ],
            ),
          ),
        ),
      ),
      if (student.notes.trim().isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TeacherCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        TeacherStrings.existingNotes,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    student.notes.trim(),
                    style: TeacherText.body.copyWith(height: 1.7),
                  ),
                ],
              ),
            ),
          ),
        ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: _buildFollowUpCard(state),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: <Widget>[
              const Text(
                TeacherStrings.attendanceHistory,
                style: TeacherText.section,
              ),
              const Spacer(),
              if (state.history.isNotEmpty)
                TeacherBadge(
                  label:
                      '${state.history.length} ${TeacherStrings.lessonLabel}',
                  foreground: AppColors.primaryDark,
                  background: AppColors.primarySoft,
                ),
            ],
          ),
        ),
      ),
      if (state.isLoading)
        const SliverToBoxAdapter(
          child: SizedBox(
            height: 100,
            child: TeacherLoadingView(label: TeacherStrings.historyLoading),
          ),
        )
      else if (state.status == TeacherStudentDetailsStatus.error)
        SliverToBoxAdapter(
          child: TeacherEmptyState(
            icon: Icons.cloud_off_rounded,
            title: TeacherStrings.historyLoadFailed,
            message: state.errorMessage ?? TeacherStrings.genericError,
            actionLabel: TeacherStrings.retry,
            onAction: () => context.read<TeacherStudentDetailsCubit>().retry(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        )
      else if (state.history.isEmpty)
        const SliverToBoxAdapter(
          child: TeacherEmptyState(
            icon: Icons.fact_check_outlined,
            title: TeacherStrings.noHistoryTitle,
            message: TeacherStrings.noHistoryMessage,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: state.history.length,
            itemBuilder: (BuildContext context, int index) {
              final TeacherAttendanceRecord record = state.history[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: _HistoryRow(
                  record: record,
                  lesson: _lessonById(record.lessonId),
                ),
              );
            },
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 22)),
    ];
  }

  Widget _buildFollowUpCard(TeacherStudentDetailsState state) {
    return TeacherCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.edit_note_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  TeacherStrings.followUp,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              ValueListenableBuilder<String>(
                valueListenable: _selectedLessonId,
                builder: (BuildContext context, String lessonId, Widget? _) {
                  final TeacherAttendanceStatus status = _statusFor(
                    lessonId,
                    state.history,
                  );
                  if (_selectedLesson == null ||
                      status == TeacherAttendanceStatus.notRecorded) {
                    return const SizedBox.shrink();
                  }
                  return AttendanceStatusChip(status: status);
                },
              ),
            ],
          ),
          const SizedBox(height: 3),
          const Text(TeacherStrings.followUpHint, style: TeacherText.small),
          const SizedBox(height: 10),
          if (_editableLessons.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: TeacherTones.warningBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: TeacherTones.warningFg,
                    ),
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      TeacherStrings.noEditableLesson,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: TeacherTones.warningFg,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...<Widget>[
            const Text(
              TeacherStrings.selectLessonLabel,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.body,
              ),
            ),
            const SizedBox(height: 5),
            ValueListenableBuilder<String>(
              valueListenable: _selectedLessonId,
              builder: (BuildContext context, String selectedId, Widget? _) {
                final String value =
                    _editableLessons.any(
                      (TeacherLesson lesson) => lesson.id == selectedId,
                    )
                    ? selectedId
                    : _editableLessons.first.id;
                return DropdownButtonFormField<String>(
                  key: ValueKey<String>(value),
                  initialValue: value,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 19,
                    color: AppColors.muted,
                  ),
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                  decoration:
                      teacherInputDecoration(
                        hint: TeacherStrings.selectLessonLabel,
                      ).copyWith(
                        contentPadding: const EdgeInsets.fromLTRB(
                          12,
                          10,
                          8,
                          10,
                        ),
                      ),
                  items: _editableLessons
                      .map(
                        (TeacherLesson lesson) => DropdownMenuItem<String>(
                          value: lesson.id,
                          child: Text(
                            '${TeacherFormatters.formatDate(lesson.dateString)}'
                            ' • ${TeacherFormatters.formatMinutes(lesson.startTime)}'
                            ' • ${lesson.groupDisplayName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: state.savingNote || state.isLoading
                      ? null
                      : _selectLesson,
                );
              },
            ),
            const SizedBox(height: 9),
            TextField(
              controller: _noteController,
              enabled: !state.savingNote,
              maxLines: 3,
              minLines: 2,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.ink,
                height: 1.55,
              ),
              cursorColor: AppColors.primary,
              decoration: teacherInputDecoration(
                hint: TeacherStrings.followUpHint,
                labelText: TeacherStrings.studentNoteTitle,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child:
                  BlocSelector<
                    TeacherStudentDetailsCubit,
                    TeacherStudentDetailsState,
                    bool
                  >(
                    selector: (TeacherStudentDetailsState state) =>
                        state.savingNote,
                    builder: (BuildContext context, bool saving) {
                      return SizedBox(
                        height: 38,
                        child: FilledButton.icon(
                          onPressed: saving ? null : _saveNote,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: saving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 16),
                          label: Text(
                            saving
                                ? TeacherStrings.saving
                                : TeacherStrings.saveNote,
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ],
      ),
    );
  }

  TeacherLesson? _lessonById(String id) {
    for (final TeacherLesson lesson in widget.workspace.lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TeacherCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      radius: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                textDirection: ltr ? TextDirection.ltr : null,
                textAlign: ltr ? TextAlign.right : TextAlign.start,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.record, required this.lesson});

  final TeacherAttendanceRecord record;
  final TeacherLesson? lesson;

  @override
  Widget build(BuildContext context) {
    final TeacherLesson? info = lesson;
    final String title = info?.groupDisplayName.isNotEmpty == true
        ? info!.groupDisplayName
        : (record.groupName.trim().isNotEmpty
              ? record.groupName.trim()
              : TeacherStrings.lessonLabel);
    final String meta = <String>[
      TeacherFormatters.formatDate(
        record.date.isNotEmpty ? record.date : (info?.dateString ?? ''),
      ),
      if (info != null)
        TeacherFormatters.formatTimeRange(info.startTime, info.endTime),
    ].join(' • ');

    return TeacherCard(
      padding: const EdgeInsets.all(10),
      radius: 14,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: TeacherTones.infoBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 15,
              color: TeacherTones.infoFg,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.cardTitle.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 1),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.small,
                ),
                if (record.notes.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    record.notes.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TeacherText.small.copyWith(color: AppColors.body),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          AttendanceStatusChip(status: record.status),
        ],
      ),
    );
  }
}
