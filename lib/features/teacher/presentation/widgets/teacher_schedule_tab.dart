import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../data/models/teacher_models.dart';
import 'teacher_ui.dart';

class _ScheduleSession {
  const _ScheduleSession({required this.group, required this.day});

  final TeacherGroup group;
  final TeacherWorkingDay day;
}

/// Weekly schedule tab with compact stats, day filters, grouped sessions and
/// upcoming lessons.
class TeacherScheduleTab extends StatefulWidget {
  const TeacherScheduleTab({
    super.key,
    required this.workspace,
    required this.onOpenAttendance,
    required this.onOpenStudents,
  });

  final TeacherWorkspace workspace;
  final ValueChanged<String> onOpenAttendance;
  final ValueChanged<String> onOpenStudents;

  @override
  State<TeacherScheduleTab> createState() => _TeacherScheduleTabState();
}

class _TeacherScheduleTabState extends State<TeacherScheduleTab> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _query = ValueNotifier<String>('');
  final ValueNotifier<String> _dayFilter = ValueNotifier<String>('all');

  @override
  void dispose() {
    _searchController.dispose();
    _query.dispose();
    _dayFilter.dispose();
    super.dispose();
  }

  List<_ScheduleSession> _allSessions() {
    final List<_ScheduleSession> rows = <_ScheduleSession>[];
    for (final TeacherGroup group in widget.workspace.groups) {
      for (final TeacherWorkingDay day in group.activeWorkingDays) {
        rows.add(_ScheduleSession(group: group, day: day));
      }
    }
    rows.sort(
      (_ScheduleSession a, _ScheduleSession b) =>
          a.day.startTime.compareTo(b.day.startTime),
    );
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final String todayKey = TeacherFormatters.dayKeyOf(now);
    final List<_ScheduleSession> allSessions = _allSessions();
    final Set<String> activeDays = allSessions
        .map((_ScheduleSession session) => session.day.day)
        .toSet();
    final int todaySessions = allSessions
        .where((_ScheduleSession session) => session.day.day == todayKey)
        .length;
    final List<TeacherLesson> upcoming = widget.workspace.upcomingLessons(
      now: now,
    );

    return ValueListenableBuilder<String>(
      valueListenable: _query,
      builder: (BuildContext context, String query, Widget? _) {
        return ValueListenableBuilder<String>(
          valueListenable: _dayFilter,
          builder: (BuildContext context, String dayFilter, Widget? _) {
            final List<_ScheduleSession> filteredSessions = allSessions.where((
              _ScheduleSession session,
            ) {
              if (dayFilter != 'all' && session.day.day != dayFilter) {
                return false;
              }
              if (query.isEmpty) return true;
              final String text =
                  '${session.group.name} ${session.group.subject}'
                      .toLowerCase();
              return text.contains(query);
            }).toList();

            final List<String> visibleDays = <String>[
              for (final String day in TeacherFormatters.weekOrder)
                if (dayFilter == 'all'
                    ? filteredSessions.any(
                        (_ScheduleSession session) => session.day.day == day,
                      )
                    : dayFilter == day)
                  day,
            ];

            final List<Object> scheduleEntries = <Object>[];
            for (final String day in visibleDays) {
              final List<_ScheduleSession> daySessions =
                  filteredSessions
                      .where(
                        (_ScheduleSession session) => session.day.day == day,
                      )
                      .toList()
                    ..sort(
                      (_ScheduleSession a, _ScheduleSession b) =>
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
                            child: TeacherStatTile(
                              icon: Icons.groups_rounded,
                              label: TeacherStrings.statGroups,
                              value: '${widget.workspace.groups.length}',
                              hint: TeacherStrings.statGroupsHint,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TeacherStatTile(
                              icon: Icons.event_repeat_rounded,
                              label: TeacherStrings.weeklySessions,
                              value: '${allSessions.length}',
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
                              icon: Icons.today_rounded,
                              label: TeacherStrings.statTodayLessons,
                              value: '$todaySessions',
                              hint: TeacherFormatters.dayLabel(todayKey),
                              foreground: TeacherTones.warningFg,
                              background: TeacherTones.warningBg,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TeacherStatTile(
                              icon: Icons.calendar_month_rounded,
                              label: TeacherStrings.activeDays,
                              value: '${activeDays.length}',
                              hint: TeacherStrings.activeDaysHint,
                              foreground: TeacherTones.successFg,
                              background: TeacherTones.successBg,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TeacherSearchField(
                        controller: _searchController,
                        hint: TeacherStrings.searchScheduleHint,
                        onChanged: (String value) =>
                            _query.value = value.trim().toLowerCase(),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 34,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: <Widget>[
                            TeacherChip(
                              label: TeacherStrings.allDays,
                              selected: dayFilter == 'all',
                              onTap: () => _dayFilter.value = 'all',
                            ),
                            for (final String day
                                in TeacherFormatters.weekOrder) ...<Widget>[
                              const SizedBox(width: 6),
                              TeacherChip(
                                label: TeacherFormatters.dayLabel(day),
                                selected: dayFilter == day,
                                icon: day == todayKey
                                    ? Icons.today_rounded
                                    : null,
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
                    child: TeacherEmptyState(
                      icon: Icons.calendar_month_outlined,
                      title:
                          widget.workspace.groups.isEmpty || allSessions.isEmpty
                          ? TeacherStrings.noSessionsTitle
                          : (query.isNotEmpty || dayFilter != 'all'
                                ? (dayFilter != 'all' && query.isEmpty
                                      ? TeacherStrings.noDaySessions
                                      : TeacherStrings.noResults)
                                : TeacherStrings.noSessionsTitle),
                      message: dayFilter != 'all' && query.isEmpty
                          ? TeacherStrings.noDaySessionsMessage
                          : (query.isNotEmpty
                                ? TeacherStrings.noResultsMessage
                                : TeacherStrings.noSessionsMessage),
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
                                (_ScheduleSession session) =>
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
                                  TeacherFormatters.dayLabel(entry),
                                  style: TeacherText.section.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                                if (entry == todayKey) ...<Widget>[
                                  const SizedBox(width: 6),
                                  const TeacherBadge(
                                    label: TeacherStrings.todayBadge,
                                    foreground: Colors.white,
                                    background: AppColors.primary,
                                  ),
                                ],
                                const Spacer(),
                                Text(
                                  '$count ${TeacherStrings.lessonsCountSuffix}',
                                  style: TeacherText.small,
                                ),
                              ],
                            ),
                          );
                        }
                        final _ScheduleSession session =
                            entry as _ScheduleSession;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SessionCard(
                            session: session,
                            onTap: () =>
                                widget.onOpenStudents(session.group.id),
                          ),
                        );
                      },
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: TeacherSectionHeader(
                      title: TeacherStrings.upcomingLessons,
                      subtitle: TeacherStrings.upcomingSubtitle,
                      trailing: upcoming.isNotEmpty
                          ? TeacherBadge(
                              label:
                                  '${upcoming.length} ${TeacherStrings.lessonsCountSuffix}',
                              foreground: AppColors.primaryDark,
                              background: AppColors.primarySoft,
                            )
                          : null,
                    ),
                  ),
                ),
                if (upcoming.isEmpty)
                  const SliverToBoxAdapter(
                    child: TeacherEmptyState(
                      icon: Icons.schedule_rounded,
                      title: TeacherStrings.upcomingEmptyTitle,
                      message: TeacherStrings.upcomingEmptyMessage,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.builder(
                      itemCount: upcoming.length,
                      itemBuilder: (BuildContext context, int index) {
                        final TeacherLesson lesson = upcoming[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _UpcomingRow(
                            lesson: lesson,
                            onTap: () => widget.onOpenAttendance(lesson.id),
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
      },
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.onTap});

  final _ScheduleSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TeacherGroup group = session.group;
    final String details = <String>[
      if (group.subject.trim().isNotEmpty) group.subject.trim(),
      if (group.location.trim().isNotEmpty)
        group.location.trim()
      else
        TeacherStrings.noLocation,
    ].join(' • ');

    return TeacherCard(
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
                  TeacherFormatters.formatMinutes(session.day.startTime),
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
                  TeacherFormatters.formatMinutes(session.day.endTime),
                  maxLines: 1,
                  style: TeacherText.small.copyWith(fontSize: 9),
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
                  group.name.trim().isEmpty ? 'مجموعة' : group.name.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.cardTitle.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 1),
                Text(
                  details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.small,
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

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({required this.lesson, required this.onTap});

  final TeacherLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      TeacherFormatters.formatDate(lesson.dateString),
      TeacherFormatters.formatTimeRange(lesson.startTime, lesson.endTime),
      if (lesson.location.trim().isNotEmpty) lesson.location.trim(),
    ].join(' • ');

    return TeacherCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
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
                  style: TeacherText.cardTitle.copyWith(fontSize: 12.5),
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
          LessonStatusChip(status: lesson.status, dot: false),
        ],
      ),
    );
  }
}
