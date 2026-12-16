import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';
import '../../data/models/student_models.dart';
import 'student_ui.dart';

/// Attendance tab: summary counters, status filters and the student's full
/// attendance history including teacher follow-up notes.
class StudentAttendanceTab extends StatefulWidget {
  const StudentAttendanceTab({super.key, required this.workspace});

  final StudentWorkspace workspace;

  @override
  State<StudentAttendanceTab> createState() => _StudentAttendanceTabState();
}

class _StudentAttendanceTabState extends State<StudentAttendanceTab> {
  final ValueNotifier<StudentAttendanceStatus?> _filter =
      ValueNotifier<StudentAttendanceStatus?>(null);

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StudentWorkspace workspace = widget.workspace;
    final StudentAttendanceStats stats = workspace.attendanceStats;
    final List<StudentAttendanceRecord> records = workspace.sortedAttendance;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: StudentMiniStat(
                      label: StudentStrings.statAttendanceRate,
                      value: stats.totalRecorded == 0
                          ? '—'
                          : '${stats.rateRounded}%',
                      color: stats.totalRecorded == 0
                          ? AppColors.primary
                          : stats.rateRounded >= 80
                          ? StudentTones.successFg
                          : stats.rateRounded >= 50
                          ? StudentTones.warningFg
                          : StudentTones.dangerFg,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StudentMiniStat(
                      label: StudentStrings.filterPresent,
                      value: '${stats.present}',
                      color: StudentTones.successFg,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StudentMiniStat(
                      label: StudentStrings.filterAbsent,
                      value: '${stats.absent}',
                      color: StudentTones.dangerFg,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StudentMiniStat(
                      label: StudentStrings.filterLate,
                      value: '${stats.late}',
                      color: StudentTones.warningFg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 34,
                child: ValueListenableBuilder<StudentAttendanceStatus?>(
                  valueListenable: _filter,
                  builder:
                      (
                        BuildContext context,
                        StudentAttendanceStatus? selected,
                        Widget? _,
                      ) {
                        return ListView(
                          scrollDirection: Axis.horizontal,
                          children: <Widget>[
                            StudentChip(
                              label: StudentStrings.all,
                              selected: selected == null,
                              onTap: () => _filter.value = null,
                            ),
                            const SizedBox(width: 6),
                            for (final StudentAttendanceStatus status
                                in <StudentAttendanceStatus>[
                                  StudentAttendanceStatus.present,
                                  StudentAttendanceStatus.absent,
                                  StudentAttendanceStatus.late,
                                ]) ...<Widget>[
                              StudentChip(
                                label: status.labelAr,
                                selected: selected == status,
                                onTap: () => _filter.value = status,
                              ),
                              const SizedBox(width: 6),
                            ],
                          ],
                        );
                      },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<StudentAttendanceStatus?>(
            valueListenable: _filter,
            builder:
                (
                  BuildContext context,
                  StudentAttendanceStatus? filter,
                  Widget? _,
                ) {
                  if (records.isEmpty) {
                    return const StudentEmptyState(
                      icon: Icons.fact_check_outlined,
                      title: StudentStrings.noAttendanceTitle,
                      message: StudentStrings.noAttendanceMessage,
                    );
                  }
                  final List<StudentAttendanceRecord> visible = filter == null
                      ? records
                      : records
                            .where(
                              (StudentAttendanceRecord record) =>
                                  record.status == filter,
                            )
                            .toList();
                  if (visible.isEmpty) {
                    return const StudentEmptyState(
                      icon: Icons.search_off_rounded,
                      title: StudentStrings.noFilteredTitle,
                      message: StudentStrings.noFilteredMessage,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                    itemCount: visible.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final StudentAttendanceRecord record = visible[index];
                      return _AttendanceRecordCard(
                        record: record,
                        lesson: workspace.lessonById(record.lessonId),
                      );
                    },
                  );
                },
          ),
        ),
      ],
    );
  }
}

class _AttendanceRecordCard extends StatelessWidget {
  const _AttendanceRecordCard({required this.record, required this.lesson});

  final StudentAttendanceRecord record;
  final StudentLesson? lesson;

  @override
  Widget build(BuildContext context) {
    final StudentLesson? info = lesson;
    final String title = info != null
        ? info.groupDisplayName
        : (record.groupName.trim().isNotEmpty
              ? record.groupName.trim()
              : StudentStrings.noData);
    final String dateValue = record.date.trim().isNotEmpty
        ? record.date
        : (info?.dateString ?? '');
    final String meta = <String>[
      StudentFormatters.formatDate(dateValue),
      if (info != null)
        StudentFormatters.formatTimeRange(info.startTime, info.endTime),
    ].join(' • ');

    final (IconData icon, Color fg, Color bg) = switch (record.status) {
      StudentAttendanceStatus.present => (
        Icons.check_circle_outline_rounded,
        StudentTones.successFg,
        StudentTones.successBg,
      ),
      StudentAttendanceStatus.absent => (
        Icons.cancel_outlined,
        StudentTones.dangerFg,
        StudentTones.dangerBg,
      ),
      StudentAttendanceStatus.late => (
        Icons.schedule_rounded,
        StudentTones.warningFg,
        StudentTones.warningBg,
      ),
      StudentAttendanceStatus.notRecorded => (
        Icons.remove_circle_outline_rounded,
        StudentTones.neutralFg,
        StudentTones.neutralBg,
      ),
    };

    return StudentCard(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: fg),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StudentText.cardTitle.copyWith(fontSize: 12.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StudentText.small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              StudentAttendanceChip(status: record.status),
            ],
          ),
          if (record.hasNote) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
              decoration: BoxDecoration(
                color: AppColors.scaffold,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 12,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        StudentStrings.teacherNoteLabel,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    record.notes.trim(),
                    style: StudentText.body.copyWith(
                      fontSize: 11.5,
                      height: 1.65,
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
