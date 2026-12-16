import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../data/models/teacher_models.dart';
import 'teacher_ui.dart';

/// Home tab: date, key metrics, today's lessons, assigned groups and upcoming
/// lessons — all in a compact scrollable feed.
class TeacherTodayTab extends StatelessWidget {
  const TeacherTodayTab({
    super.key,
    required this.workspace,
    required this.onOpenAttendance,
    required this.onOpenStudents,
    required this.onOpenSchedule,
    required this.onOpenReports,
  });

  final TeacherWorkspace workspace;
  final ValueChanged<String> onOpenAttendance;
  final ValueChanged<String> onOpenStudents;
  final VoidCallback onOpenSchedule;
  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final String today = TeacherFormatters.todayString(now);
    final List<TeacherLesson> todayLessons = workspace.lessonsForDate(today);
    final int pendingToday = todayLessons
        .where(
          (TeacherLesson lesson) =>
              lesson.isEditable && !lesson.isAttendanceRecorded,
        )
        .length;
    final List<TeacherLesson> upcoming = workspace
        .upcomingLessons(now: now)
        .take(5)
        .toList();

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 22),
          sliver: SliverList.list(
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      TeacherFormatters.formatLongDateAr(now),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.body,
                      ),
                    ),
                  ),
                  _QuickPill(
                    icon: Icons.bar_chart_rounded,
                    label: TeacherStrings.reportsAction,
                    onTap: onOpenReports,
                  ),
                  const SizedBox(width: 6),
                  _QuickPill(
                    icon: Icons.calendar_month_rounded,
                    label: TeacherStrings.navSchedule,
                    onTap: onOpenSchedule,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TeacherStatTile(
                      icon: Icons.today_rounded,
                      label: TeacherStrings.statTodayLessons,
                      value: '${todayLessons.length}',
                      hint: TeacherStrings.today,
                      onTap: onOpenSchedule,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TeacherStatTile(
                      icon: Icons.groups_rounded,
                      label: TeacherStrings.statGroups,
                      value: '${workspace.groups.length}',
                      hint: TeacherStrings.statGroupsHint,
                      foreground: TeacherTones.infoFg,
                      background: TeacherTones.infoBg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TeacherStatTile(
                      icon: Icons.people_alt_rounded,
                      label: TeacherStrings.statStudents,
                      value: '${workspace.students.length}',
                      hint: TeacherStrings.statStudentsHint,
                      foreground: TeacherTones.successFg,
                      background: TeacherTones.successBg,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TeacherStatTile(
                      icon: Icons.fact_check_rounded,
                      label: TeacherStrings.statPending,
                      value: '$pendingToday',
                      hint: pendingToday > 0
                          ? TeacherStrings.pendingTodo
                          : TeacherStrings.pendingDone,
                      foreground: pendingToday > 0
                          ? TeacherTones.warningFg
                          : TeacherTones.successFg,
                      background: pendingToday > 0
                          ? TeacherTones.warningBg
                          : TeacherTones.successBg,
                      onTap: onOpenSchedule,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TeacherSectionHeader(
                title: TeacherStrings.todayLessons,
                subtitle: TeacherFormatters.formatLongDateAr(now),
                trailing: TeacherBadge(
                  label:
                      '${todayLessons.length} ${TeacherStrings.lessonsCountSuffix}',
                  foreground: AppColors.primaryDark,
                  background: AppColors.primarySoft,
                ),
              ),
              const SizedBox(height: 8),
              if (todayLessons.isEmpty)
                const TeacherEmptyState(
                  icon: Icons.event_available_rounded,
                  title: TeacherStrings.todayEmptyTitle,
                  message: TeacherStrings.todayEmptyMessage,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                )
              else
                for (final TeacherLesson lesson in todayLessons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _TodayLessonCard(
                      lesson: lesson,
                      onOpen: () => onOpenAttendance(lesson.id),
                    ),
                  ),
              const SizedBox(height: 12),
              TeacherSectionHeader(
                title: TeacherStrings.groupsTitle,
                subtitle: TeacherStrings.groupsSubtitle,
                trailing: TeacherBadge(
                  label:
                      '${workspace.groups.length} ${TeacherStrings.groupsCountSuffix}',
                  foreground: AppColors.primaryDark,
                  background: AppColors.primarySoft,
                ),
              ),
              const SizedBox(height: 8),
              if (workspace.groups.isEmpty)
                const TeacherEmptyState(
                  icon: Icons.groups_outlined,
                  title: TeacherStrings.noGroups,
                  message: TeacherStrings.noGroupsMessage,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                )
              else
                for (final TeacherGroup group in workspace.groups)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _GroupRow(
                      group: group,
                      studentsCount: workspace.studentsInGroup(group.id),
                      onTap: () => onOpenStudents(group.id),
                    ),
                  ),
              const SizedBox(height: 12),
              const TeacherSectionHeader(
                title: TeacherStrings.upcomingTitle,
                subtitle: TeacherStrings.upcomingSubtitle,
              ),
              const SizedBox(height: 8),
              if (upcoming.isEmpty)
                const TeacherEmptyState(
                  icon: Icons.schedule_rounded,
                  title: TeacherStrings.upcomingEmptyTitle,
                  message: TeacherStrings.upcomingEmptyMessage,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                )
              else
                for (final TeacherLesson lesson in upcoming)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _UpcomingLessonRow(
                      lesson: lesson,
                      onTap: () => onOpenAttendance(lesson.id),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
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
              Icon(icon, size: 14, color: AppColors.primaryDark),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayLessonCard extends StatelessWidget {
  const _TodayLessonCard({required this.lesson, required this.onOpen});

  final TeacherLesson lesson;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final bool pending = lesson.isEditable && !lesson.isAttendanceRecorded;
    final String details = <String>[
      if (lesson.subject.trim().isNotEmpty) lesson.subject.trim(),
      if (lesson.location.trim().isNotEmpty) lesson.location.trim(),
    ].join(' • ');

    return TeacherCard(
      onTap: onOpen,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  lesson.groupDisplayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.cardTitle,
                ),
              ),
              const SizedBox(width: 6),
              LessonStatusChip(status: lesson.status),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              const Icon(
                Icons.schedule_rounded,
                size: 13,
                color: AppColors.muted,
              ),
              const SizedBox(width: 4),
              Text(
                TeacherFormatters.formatTimeRange(
                  lesson.startTime,
                  lesson.endTime,
                ),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.body,
                ),
              ),
              if (details.isNotEmpty) ...<Widget>[
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '• $details',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TeacherText.small,
                  ),
                ),
              ] else
                const Spacer(),
              const SizedBox(width: 6),
              Text(
                lesson.isAttendanceRecorded
                    ? TeacherStrings.attendanceDone
                    : TeacherStrings.attendancePending,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: lesson.isAttendanceRecorded
                      ? TeacherTones.successFg
                      : TeacherTones.warningFg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: lesson.isAttendanceRecorded
                    ? Text(
                        '${TeacherStrings.statusPresent} ${lesson.presentCount}'
                        ' • ${TeacherStrings.statusAbsent} ${lesson.absentCount}'
                        ' • ${TeacherStrings.statusLate} ${lesson.lateCount}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.body,
                        ),
                      )
                    : Text(
                        pending
                            ? TeacherStrings.attendancePending
                            : lesson.status.labelAr,
                        style: TeacherText.small,
                      ),
              ),
              const SizedBox(width: 8),
              _ActionPill(
                label: lesson.isEditable
                    ? TeacherStrings.openAttendance
                    : TeacherStrings.viewAttendance,
                icon: lesson.isEditable
                    ? Icons.check_rounded
                    : Icons.visibility_outlined,
                primary: pending,
                onTap: onOpen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(color: primary ? AppColors.primary : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 13,
                color: primary ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: primary ? Colors.white : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({
    required this.group,
    required this.studentsCount,
    required this.onTap,
  });

  final TeacherGroup group;
  final int studentsCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String schedule = TeacherFormatters.scheduleLabel(group);
    final String meta = <String>[
      group.subject.trim().isEmpty ? 'بدون مادة' : group.subject.trim(),
      '$studentsCount ${TeacherStrings.studentsCountSuffix}',
      if (schedule.isNotEmpty) schedule,
    ].join(' • ');

    return TeacherCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.groups_2_outlined,
              size: 17,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  group.name.trim().isEmpty ? 'مجموعة' : group.name.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.cardTitle,
                ),
                const SizedBox(height: 1),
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
          const Icon(
            Icons.chevron_left_rounded,
            size: 20,
            color: AppColors.subtle,
          ),
        ],
      ),
    );
  }
}

class _UpcomingLessonRow extends StatelessWidget {
  const _UpcomingLessonRow({required this.lesson, required this.onTap});

  final TeacherLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TeacherCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: TeacherTones.infoBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 16,
              color: TeacherTones.infoFg,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  lesson.groupDisplayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.cardTitle,
                ),
                const SizedBox(height: 1),
                Text(
                  '${TeacherFormatters.formatDate(lesson.dateString)} • '
                  '${TeacherFormatters.formatTimeRange(lesson.startTime, lesson.endTime)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.small,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          LessonStatusChip(status: lesson.status, dot: false),
        ],
      ),
    );
  }
}
