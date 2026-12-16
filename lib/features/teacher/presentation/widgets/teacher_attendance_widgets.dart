import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../data/models/teacher_models.dart';
import 'teacher_ui.dart';

/// Horizontal selector card for one lesson in the attendance strip.
class AttendanceLessonStripCard extends StatelessWidget {
  const AttendanceLessonStripCard({
    super.key,
    required this.lesson,
    required this.selected,
    required this.onTap,
  });

  final TeacherLesson lesson;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? Colors.white : AppColors.ink;
    final Color metaColor = selected
        ? Colors.white.withValues(alpha: 0.78)
        : AppColors.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: lesson.groupDisplayName,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: 152,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.borderSoft,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        lesson.groupDisplayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: foreground,
                          height: 1.35,
                        ),
                      ),
                    ),
                    if (lesson.isAttendanceRecorded)
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: selected ? Colors.white : TeacherTones.successFg,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${TeacherFormatters.formatDate(lesson.dateString)} • '
                  '${TeacherFormatters.formatMinutes(lesson.startTime)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: metaColor,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    LessonStatusChip(status: lesson.status, dot: false),
                    const Spacer(),
                    if (selected)
                      const Icon(
                        Icons.arrow_back_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three-state attendance picker (present / absent / late) with large touch
/// targets and color-coded selected state.
class AttendanceSegmentedControl extends StatelessWidget {
  const AttendanceSegmentedControl({
    super.key,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final TeacherAttendanceStatus value;
  final bool enabled;
  final ValueChanged<TeacherAttendanceStatus> onChanged;

  static const List<TeacherAttendanceStatus> _options =
      <TeacherAttendanceStatus>[
        TeacherAttendanceStatus.present,
        TeacherAttendanceStatus.absent,
        TeacherAttendanceStatus.late,
      ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int index = 0; index < _options.length; index += 1) ...<Widget>[
          if (index > 0) const SizedBox(width: 6),
          Expanded(
            child: _SegmentButton(
              status: _options[index],
              selected: value == _options[index],
              enabled: enabled,
              onTap: () => onChanged(_options[index]),
            ),
          ),
        ],
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.status,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final TeacherAttendanceStatus status;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (status) {
      TeacherAttendanceStatus.present => (
        TeacherTones.successFg,
        TeacherTones.successBg,
      ),
      TeacherAttendanceStatus.absent => (
        TeacherTones.dangerFg,
        TeacherTones.dangerBg,
      ),
      _ => (TeacherTones.warningFg, TeacherTones.warningBg),
    };

    final Color textColor = selected
        ? fg
        : (enabled ? AppColors.body : AppColors.subtle);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: status.labelAr,
      child: Material(
        color: selected ? bg : AppColors.scaffold,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? fg.withValues(alpha: 0.28) : AppColors.borderSoft,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Container(
            height: 34,
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (selected) ...<Widget>[
                  Icon(Icons.check_circle_rounded, size: 13, color: fg),
                  const SizedBox(width: 3),
                ],
                Text(
                  status.labelAr,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact student row with attendance picker and follow-up note action.
class AttendanceRosterTile extends StatelessWidget {
  const AttendanceRosterTile({
    super.key,
    required this.student,
    required this.status,
    required this.note,
    required this.enabled,
    required this.onStatusChanged,
    required this.onEditNote,
  });

  final TeacherStudent student;
  final TeacherAttendanceStatus status;
  final String note;
  final bool enabled;
  final ValueChanged<TeacherAttendanceStatus> onStatusChanged;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final bool hasNote = note.trim().isNotEmpty;
    final String meta = <String>[
      if (student.studentNumber.trim().isNotEmpty) student.studentNumber.trim(),
      if (student.phone.trim().isNotEmpty) student.phone.trim(),
    ].join(' • ');

    return TeacherCard(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              TeacherAvatar(name: student.name, size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      student.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TeacherText.cardTitle.copyWith(fontSize: 12.5),
                    ),
                    if (meta.isNotEmpty)
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TeacherText.small,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (enabled)
                Tooltip(
                  message: hasNote
                      ? TeacherStrings.editNote
                      : TeacherStrings.addNote,
                  child: Material(
                    color: hasNote ? AppColors.primarySoft : AppColors.scaffold,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onEditNote,
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(
                          hasNote
                              ? Icons.sticky_note_2_rounded
                              : Icons.note_add_outlined,
                          size: 16,
                          color: hasNote ? AppColors.primary : AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          AttendanceSegmentedControl(
            value: status,
            enabled: enabled,
            onChanged: onStatusChanged,
          ),
          if (hasNote) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.scaffold,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 11,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      note.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TeacherText.small.copyWith(color: AppColors.body),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact bottom sheet used to add or edit a student's follow-up note.
class StudentNoteSheet extends StatefulWidget {
  const StudentNoteSheet({
    super.key,
    required this.studentName,
    required this.initialNote,
    required this.onSave,
  });

  final String studentName;
  final String initialNote;
  final ValueChanged<String> onSave;

  @override
  State<StudentNoteSheet> createState() => _StudentNoteSheetState();
}

class _StudentNoteSheetState extends State<StudentNoteSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    widget.onSave(_controller.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.sticky_note_2_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Text(
                            TeacherStrings.studentNoteTitle,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              height: 1.35,
                            ),
                          ),
                          Text(
                            widget.studentName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TeacherText.caption,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: TeacherStrings.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 19),
                      color: AppColors.muted,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  TeacherStrings.noteClearedHint,
                  style: TeacherText.small,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLines: 3,
                  minLines: 2,
                  textInputAction: TextInputAction.newline,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ink,
                    height: 1.6,
                  ),
                  cursorColor: AppColors.primary,
                  decoration: teacherInputDecoration(
                    hint: TeacherStrings.studentNoteHint,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          shape: const StadiumBorder(),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: const Text(TeacherStrings.close),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 17),
                        label: const Text(TeacherStrings.save),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Helper used by the attendance tab to open the note sheet for a student.
Future<void> openStudentNoteSheet(
  BuildContext context, {
  required String studentName,
  required String initialNote,
  required ValueChanged<String> onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext _) => StudentNoteSheet(
      studentName: studentName,
      initialNote: initialNote,
      onSave: onSave,
    ),
  );
}
