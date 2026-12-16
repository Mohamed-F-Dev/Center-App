import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';
import '../../data/models/student_models.dart';
import 'student_group_sheet.dart';
import 'student_ui.dart';

/// Home tab for the parent/student portal: quick metrics, next lesson,
/// today's lessons, latest teacher notes and enrolled groups.
class StudentHomeTab extends StatelessWidget {
  const StudentHomeTab({
    super.key,
    required this.workspace,
    required this.onOpenAttendance,
    required this.onOpenSchedule,
    required this.onOpenFinance,
  });

  final StudentWorkspace workspace;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenSchedule;
  final VoidCallback onOpenFinance;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final String today = StudentFormatters.todayString(now);
    final StudentAttendanceStats stats = workspace.attendanceStats;
    final List<StudentLesson> upcoming = workspace.upcomingLessons(now: now);
    final int upcomingCount = upcoming
        .where((StudentLesson lesson) => lesson.status.isUpcomingCandidate)
        .length;
    final StudentLesson? nextLesson = workspace.nextLesson(now: now);
    final List<StudentLesson> todayLessons = workspace.lessonsForDate(today);
    final List<StudentAttendanceRecord> notes = workspace.teacherNotes
        .take(3)
        .toList();
    final StudentMonthDues dues = workspace.currentMonthDues(now: now);

    final (Color rateFg, Color rateBg) = stats.totalRecorded == 0
        ? (AppColors.primary, AppColors.primarySoft)
        : (stats.rateRounded >= 80
              ? (StudentTones.successFg, StudentTones.successBg)
              : stats.rateRounded >= 50
              ? (StudentTones.warningFg, StudentTones.warningBg)
              : (StudentTones.dangerFg, StudentTones.dangerBg));

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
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
                      StudentFormatters.formatLongDateAr(now),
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
                  StudentBadge(
                    label: workspace.student.displayCode,
                    foreground: AppColors.primaryDark,
                    background: AppColors.primarySoft,
                    icon: Icons.badge_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: StudentStatTile(
                      icon: Icons.fact_check_rounded,
                      label: StudentStrings.statAttendanceRate,
                      value: stats.totalRecorded == 0
                          ? '—'
                          : '${stats.rateRounded}%',
                      hint: StudentStrings.statAttendanceHint,
                      foreground: rateFg,
                      background: rateBg,
                      onTap: onOpenAttendance,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StudentStatTile(
                      icon: Icons.event_busy_rounded,
                      label: StudentStrings.statAbsences,
                      value: '${stats.absent}',
                      hint: stats.late > 0
                          ? StudentStrings.statAbsenceHint.replaceAll(
                              '{count}',
                              '${stats.late}',
                            )
                          : StudentStrings.statAbsenceNoLate,
                      foreground: stats.absent > 0
                          ? StudentTones.dangerFg
                          : StudentTones.successFg,
                      background: stats.absent > 0
                          ? StudentTones.dangerBg
                          : StudentTones.successBg,
                      onTap: onOpenAttendance,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: StudentStatTile(
                      icon: Icons.event_available_rounded,
                      label: StudentStrings.statUpcoming,
                      value: '$upcomingCount',
                      hint: upcomingCount > 0
                          ? StudentStrings.statUpcomingHint
                          : StudentStrings.statUpcomingNone,
                      foreground: StudentTones.infoFg,
                      background: StudentTones.infoBg,
                      onTap: onOpenSchedule,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StudentStatTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: StudentStrings.statDue,
                      value: dues.hasDues
                          ? StudentFormatters.formatCurrency(
                              dues.remainingTotal,
                            )
                          : '—',
                      hint: dues.hasDues ? null : StudentStrings.statDueNone,
                      foreground: !dues.hasDues
                          ? StudentTones.neutralFg
                          : dues.remainingTotal <= 0
                          ? StudentTones.successFg
                          : StudentTones.warningFg,
                      background: !dues.hasDues
                          ? StudentTones.neutralBg
                          : dues.remainingTotal <= 0
                          ? StudentTones.successBg
                          : StudentTones.warningBg,
                      onTap: onOpenFinance,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const StudentSectionHeader(title: StudentStrings.nextLessonTitle),
              const SizedBox(height: 8),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: nextLesson == null
                ? const _CompactEmptyCard(
                    icon: Icons.event_available_rounded,
                    title: StudentStrings.nextLessonEmptyTitle,
                    message: StudentStrings.nextLessonEmptyMessage,
                  )
                : _NextLessonCard(
                    lesson: nextLesson,
                    now: now,
                    onTap: onOpenSchedule,
                  ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          sliver: SliverToBoxAdapter(
            child: StudentSectionHeader(
              title: StudentStrings.todayLessonsTitle,
              trailing: todayLessons.isNotEmpty
                  ? StudentBadge(
                      label:
                          '${todayLessons.length} ${StudentStrings.lessonsCountSuffix}',
                      foreground: AppColors.primaryDark,
                      background: AppColors.primarySoft,
                    )
                  : null,
            ),
          ),
        ),
        if (todayLessons.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _CompactEmptyCard(
                icon: Icons.event_available_rounded,
                title: StudentStrings.todayLessonsEmptyTitle,
                message: StudentStrings.todayLessonsEmptyMessage,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverList.builder(
              itemCount: todayLessons.length,
              itemBuilder: (BuildContext context, int index) {
                final StudentLesson lesson = todayLessons[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TodayLessonCard(
                    lesson: lesson,
                    attendanceStatus: workspace.attendanceStatusForLesson(
                      lesson.id,
                    ),
                  ),
                );
              },
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          sliver: SliverToBoxAdapter(
            child: StudentSectionHeader(
              title: StudentStrings.notesTitle,
              subtitle: StudentStrings.notesSubtitle,
              trailing: notes.isEmpty
                  ? null
                  : const Text(
                      StudentStrings.viewAll,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
              onTrailingTap: onOpenAttendance,
            ),
          ),
        ),
        if (notes.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _CompactEmptyCard(
                icon: Icons.sticky_note_2_outlined,
                title: StudentStrings.notesEmptyTitle,
                message: StudentStrings.notesEmptyMessage,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverList.builder(
              itemCount: notes.length,
              itemBuilder: (BuildContext context, int index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _NotePreviewCard(
                    record: notes[index],
                    lesson: workspace.lessonById(notes[index].lessonId),
                  ),
                );
              },
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          sliver: SliverToBoxAdapter(
            child: StudentSectionHeader(
              title: StudentStrings.groupsTitle,
              subtitle: StudentStrings.groupsSubtitle,
              trailing: workspace.groups.isNotEmpty
                  ? StudentBadge(
                      label:
                          '${workspace.groups.length} ${StudentStrings.groupsCountSuffix}',
                      foreground: AppColors.primaryDark,
                      background: AppColors.primarySoft,
                    )
                  : null,
            ),
          ),
        ),
        if (workspace.groups.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: _CompactEmptyCard(
                icon: Icons.groups_outlined,
                title: StudentStrings.groupsEmptyTitle,
                message: StudentStrings.groupsEmptyMessage,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: workspace.groups.length,
              itemBuilder: (BuildContext context, int index) {
                final StudentGroup group = workspace.groups[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _GroupRow(
                    group: group,
                    onTap: () =>
                        showStudentGroupDetailsSheet(context, group: group),
                  ),
                );
              },
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
      ],
    );
  }
}

class _CompactEmptyCard extends StatelessWidget {
  const _CompactEmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return StudentCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: AppColors.primary),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: StudentText.cardTitle.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 1),
                Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: StudentText.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({
    required this.lesson,
    required this.now,
    required this.onTap,
  });

  final StudentLesson lesson;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String details = <String>[
      if (lesson.subject.trim().isNotEmpty) lesson.subject.trim(),
      StudentFormatters.relativeDateLabel(lesson.dateString, now: now),
      StudentFormatters.formatTimeRange(lesson.startTime, lesson.endTime),
      if (lesson.location.trim().isNotEmpty) lesson.location.trim(),
    ].join(' • ');

    return StudentCard(
      onTap: onTap,
      borderColor: AppColors.primary.withValues(alpha: 0.26),
      backgroundColor: Color.alphaBlend(
        AppColors.primary.withValues(alpha: 0.045),
        AppColors.surface,
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              size: 19,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        lesson.groupDisplayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StudentText.cardTitle.copyWith(fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StudentLessonStatusChip(status: lesson.status),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  details,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.body,
                    height: 1.5,
                  ),
                ),
                if (lesson.teacherName.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    lesson.teacherName.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StudentText.small,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Padding(
            padding: EdgeInsets.only(top: 9),
            child: Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: AppColors.subtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayLessonCard extends StatelessWidget {
  const _TodayLessonCard({
    required this.lesson,
    required this.attendanceStatus,
  });

  final StudentLesson lesson;
  final StudentAttendanceStatus attendanceStatus;

  @override
  Widget build(BuildContext context) {
    final String details = <String>[
      if (lesson.subject.trim().isNotEmpty) lesson.subject.trim(),
      lesson.location.trim().isEmpty
          ? StudentStrings.noLocation
          : lesson.location.trim(),
    ].join(' • ');

    return StudentCard(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      child: Row(
        children: <Widget>[
          Container(
            width: 64,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  StudentFormatters.formatMinutes(lesson.startTime),
                  maxLines: 1,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                    height: 1.3,
                  ),
                ),
                Text(
                  StudentFormatters.formatMinutes(lesson.endTime),
                  maxLines: 1,
                  style: StudentText.small.copyWith(fontSize: 9),
                ),
              ],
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
                  style: StudentText.cardTitle.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 1),
                Text(
                  details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StudentText.small,
                ),
                if (attendanceStatus !=
                    StudentAttendanceStatus.notRecorded) ...[
                  const SizedBox(height: 5),
                  StudentAttendanceChip(status: attendanceStatus),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          StudentLessonStatusChip(status: lesson.status, dot: false),
        ],
      ),
    );
  }
}

class _NotePreviewCard extends StatelessWidget {
  const _NotePreviewCard({required this.record, required this.lesson});

  final StudentAttendanceRecord record;
  final StudentLesson? lesson;

  @override
  Widget build(BuildContext context) {
    final String title;
    if (lesson != null && lesson!.groupDisplayName.isNotEmpty) {
      title = lesson!.groupDisplayName;
    } else if (record.groupName.trim().isNotEmpty) {
      title = record.groupName.trim();
    } else {
      title = StudentStrings.notesTitle;
    }
    final String dateLabel = StudentFormatters.relativeDateLabel(record.date);

    return StudentCard(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.sticky_note_2_outlined,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StudentText.cardTitle.copyWith(fontSize: 12),
                ),
              ),
              const SizedBox(width: 6),
              Text(dateLabel, style: StudentText.small),
              const SizedBox(width: 6),
              StudentAttendanceChip(status: record.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            record.notes.trim(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: StudentText.body.copyWith(fontSize: 12, height: 1.65),
          ),
        ],
      ),
    );
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({required this.group, required this.onTap});

  final StudentGroup group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String schedule = StudentFormatters.scheduleLabel(group);
    final String meta = <String>[
      group.subject.trim().isEmpty
          ? StudentStrings.noData
          : group.subject.trim(),
      if (schedule.isNotEmpty) schedule,
    ].join(' • ');

    return StudentCard(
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
                  group.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StudentText.cardTitle,
                ),
                const SizedBox(height: 1),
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
