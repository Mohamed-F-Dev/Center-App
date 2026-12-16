import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';
import '../../data/models/student_models.dart';
import 'student_group_sheet.dart';
import 'student_ui.dart';

class _StudentSession {
  const _StudentSession({required this.group, required this.day});

  final StudentGroup group;
  final StudentWorkingDay day;
}

/// Weekly schedule tab with compact summary stats, day filters, grouped
/// sessions and upcoming lessons.
class StudentScheduleTab extends StatefulWidget {
  const StudentScheduleTab({super.key, required this.workspace});

  final StudentWorkspace workspace;

  @override
  State<StudentScheduleTab> createState() => _StudentScheduleTabState();
}

class _StudentScheduleTabState extends State<StudentScheduleTab> {
  final ValueNotifier<String> _dayFilter = ValueNotifier<String>('all');

  @override
  void dispose() {
    _dayFilter.dispose();
    super.dispose();
  }

  List<_StudentSession> _allSessions() {
    final List<_StudentSession> rows = <_StudentSession>[];
    for (final StudentGroup group in widget.workspace.groups) {
      for (final StudentWorkingDay day in group.activeWorkingDays) {
        rows.add(_StudentSession(group: group, day: day));
      }
    }
    rows.sort(
      (_StudentSession a, _StudentSession b) =>
          a.day.startTime.compareTo(b.day.startTime),
    );
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final String todayKey = StudentFormatters.dayKeyOf(now);
    final List<_StudentSession> allSessions = _allSessions();
    final Set<String> activeDays = allSessions
        .map((_StudentSession session) => session.day.day)
        .toSet();
    final int todaySessions = allSessions
        .where((_StudentSession session) => session.day.day == todayKey)
        .length;
    final List<StudentLesson> upcoming = widget.workspace.upcomingLessons(
      now: now,
    );

    return ValueListenableBuilder<String>(
      valueListenable: _dayFilter,
      builder: (BuildContext context, String dayFilter, Widget? _) {
        final List<_StudentSession> filteredSessions = dayFilter == 'all'
            ? allSessions
            : allSessions
                  .where(
                    (_StudentSession session) => session.day.day == dayFilter,
                  )
                  .toList();

        final List<String> visibleDays = <String>[
          for (final String day in StudentFormatters.weekOrder)
            if (dayFilter == 'all'
                ? filteredSessions.any(
                    (_StudentSession session) => session.day.day == day,
                  )
                : dayFilter == day)
              day,
        ];

        final List<Object> scheduleEntries = <Object>[];
        for (final String day in visibleDays) {
          final List<_StudentSession> daySessions =
              filteredSessions
                  .where((_StudentSession session) => session.day.day == day)
                  .toList()
                ..sort(
                  (_StudentSession a, _StudentSession b) =>
                      a.day.startTime.compareTo(b.day.startTime),
                );
          scheduleEntries
            ..add(day)
            ..addAll(daySessions);
        }

        return CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              sliver: SliverList.list(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StudentStatTile(
                          icon: Icons.groups_rounded,
                          label: StudentStrings.statGroups,
                          value: '${widget.workspace.groups.length}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StudentStatTile(
                          icon: Icons.event_repeat_rounded,
                          label: StudentStrings.statWeeklySessions,
                          value: '${allSessions.length}',
                          foreground: StudentTones.infoFg,
                          background: StudentTones.infoBg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StudentStatTile(
                          icon: Icons.today_rounded,
                          label: StudentStrings.statTodaySessions,
                          value: '$todaySessions',
                          hint: StudentFormatters.dayLabel(todayKey),
                          foreground: StudentTones.warningFg,
                          background: StudentTones.warningBg,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StudentStatTile(
                          icon: Icons.calendar_month_rounded,
                          label: StudentStrings.statActiveDays,
                          value: '${activeDays.length}',
                          hint: StudentStrings.statActiveDaysHint,
                          foreground: StudentTones.successFg,
                          background: StudentTones.successBg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: <Widget>[
                        StudentChip(
                          label: StudentStrings.allDays,
                          selected: dayFilter == 'all',
                          onTap: () => _dayFilter.value = 'all',
                        ),
                        for (final String day
                            in StudentFormatters.weekOrder) ...<Widget>[
                          const SizedBox(width: 6),
                          StudentChip(
                            label: StudentFormatters.dayLabel(day),
                            selected: dayFilter == day,
                            icon: day == todayKey ? Icons.today_rounded : null,
                            onTap: () => _dayFilter.value = day,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            if (scheduleEntries.isEmpty)
              SliverToBoxAdapter(
                child: StudentEmptyState(
                  icon: Icons.calendar_month_outlined,
                  title:
                      widget.workspace.groups.isEmpty ||
                          allSessions.isEmpty ||
                          dayFilter == 'all'
                      ? StudentStrings.noSessionsTitle
                      : StudentStrings.noDaySessions,
                  message:
                      (widget.workspace.groups.isEmpty ||
                          allSessions.isEmpty ||
                          dayFilter == 'all')
                      ? StudentStrings.noSessionsMessage
                      : StudentStrings.noDaySessionsMessage,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 22,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: scheduleEntries.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Object entry = scheduleEntries[index];
                    if (entry is String) {
                      final int count = filteredSessions
                          .where(
                            (_StudentSession session) =>
                                session.day.day == entry,
                          )
                          .length;
                      return Padding(
                        padding: EdgeInsets.only(
                          top: index == 0 ? 0 : 10,
                          bottom: 7,
                        ),
                        child: Row(
                          children: <Widget>[
                            Text(
                              StudentFormatters.dayLabel(entry),
                              style: StudentText.section.copyWith(fontSize: 13),
                            ),
                            if (entry == todayKey) ...<Widget>[
                              const SizedBox(width: 6),
                              const StudentBadge(
                                label: StudentStrings.todayBadge,
                                foreground: Colors.white,
                                background: AppColors.primary,
                              ),
                            ],
                            const Spacer(),
                            Text(
                              '$count ${StudentStrings.sessionsCountSuffix}',
                              style: StudentText.small,
                            ),
                          ],
                        ),
                      );
                    }
                    final _StudentSession session = entry as _StudentSession;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ScheduleSessionCard(
                        session: session,
                        onTap: () => showStudentGroupDetailsSheet(
                          context,
                          group: session.group,
                        ),
                      ),
                    );
                  },
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: StudentSectionHeader(
                  title: StudentStrings.upcomingTitle,
                  subtitle: StudentStrings.upcomingSubtitle,
                  trailing: upcoming.isNotEmpty
                      ? StudentBadge(
                          label:
                              '${upcoming.length} ${StudentStrings.lessonsCountSuffix}',
                          foreground: AppColors.primaryDark,
                          background: AppColors.primarySoft,
                        )
                      : null,
                ),
              ),
            ),
            if (upcoming.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _ScheduleEmptyCard(),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: upcoming.length,
                  itemBuilder: (BuildContext context, int index) {
                    final StudentLesson lesson = upcoming[index];
                    final StudentGroup? group = widget.workspace.groupById(
                      lesson.groupId,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _UpcomingLessonCard(
                        lesson: lesson,
                        now: now,
                        onTap: group == null
                            ? null
                            : () => showStudentGroupDetailsSheet(
                                context,
                                group: group,
                              ),
                      ),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 22)),
          ],
        );
      },
    );
  }
}

class _ScheduleEmptyCard extends StatelessWidget {
  const _ScheduleEmptyCard();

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
            child: const Icon(
              Icons.schedule_rounded,
              size: 17,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 9),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  StudentStrings.upcomingEmptyTitle,
                  style: StudentText.cardTitle,
                ),
                SizedBox(height: 1),
                Text(
                  StudentStrings.upcomingEmptyMessage,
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

class _ScheduleSessionCard extends StatelessWidget {
  const _ScheduleSessionCard({required this.session, required this.onTap});

  final _StudentSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StudentGroup group = session.group;
    final String details = <String>[
      if (group.subject.trim().isNotEmpty) group.subject.trim(),
      if (group.location.trim().isNotEmpty)
        group.location.trim()
      else
        StudentStrings.noLocation,
    ].join(' • ');

    return StudentCard(
      onTap: onTap,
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
                  StudentFormatters.formatMinutes(session.day.startTime),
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
                  StudentFormatters.formatMinutes(session.day.endTime),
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
                  group.displayName,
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
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_left_rounded,
            size: 19,
            color: AppColors.subtle,
          ),
        ],
      ),
    );
  }
}

class _UpcomingLessonCard extends StatelessWidget {
  const _UpcomingLessonCard({
    required this.lesson,
    required this.now,
    required this.onTap,
  });

  final StudentLesson lesson;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      StudentFormatters.relativeDateLabel(lesson.dateString, now: now),
      StudentFormatters.formatTimeRange(lesson.startTime, lesson.endTime),
      if (lesson.location.trim().isNotEmpty) lesson.location.trim(),
    ].join(' • ');

    return StudentCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: StudentTones.infoBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 16,
              color: StudentTones.infoFg,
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
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StudentText.small,
                ),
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
