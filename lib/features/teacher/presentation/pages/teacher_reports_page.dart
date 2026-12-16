import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../data/models/teacher_models.dart';
import '../widgets/teacher_ui.dart';

/// Compact attendance reports page opened from the teacher home tab.
class TeacherReportsPage extends StatefulWidget {
  const TeacherReportsPage({super.key, required this.workspace});

  final TeacherWorkspace workspace;

  @override
  State<TeacherReportsPage> createState() => _TeacherReportsPageState();
}

class _TeacherReportsPageState extends State<TeacherReportsPage> {
  final ValueNotifier<String> _groupFilter = ValueNotifier<String>('all');

  @override
  void dispose() {
    _groupFilter.dispose();
    super.dispose();
  }

  List<TeacherLesson> _recordedLessons() {
    return widget.workspace.lessons
        .where(
          (TeacherLesson lesson) =>
              lesson.isAttendanceRecorded ||
              lesson.status == TeacherLessonStatus.completed,
        )
        .toList()
      ..sort((TeacherLesson a, TeacherLesson b) {
        final int byDate = b.dateString.compareTo(a.dateString);
        if (byDate != 0) return byDate;
        return b.startTime.compareTo(a.startTime);
      });
  }

  @override
  Widget build(BuildContext context) {
    final List<TeacherLesson> recordedLessons = _recordedLessons();

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.scaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              TeacherStrings.reportsTitle,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                height: 1.35,
              ),
            ),
            Text(
              TeacherStrings.reportsSubtitle,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      body: ValueListenableBuilder<String>(
        valueListenable: _groupFilter,
        builder: (BuildContext context, String groupFilter, Widget? _) {
          final List<TeacherLesson> filtered = groupFilter == 'all'
              ? recordedLessons
              : recordedLessons
                    .where(
                      (TeacherLesson lesson) => lesson.groupId == groupFilter,
                    )
                    .toList();

          int present = 0;
          int absent = 0;
          int late = 0;
          for (final TeacherLesson lesson in filtered) {
            present += lesson.presentCount;
            absent += lesson.absentCount;
            late += lesson.lateCount;
          }
          final int marked = present + absent + late;
          final int rate = marked > 0 ? ((present / marked) * 100).round() : 0;

          final List<_GroupStat> groupStats =
              widget.workspace.groups.map((TeacherGroup group) {
                int groupPresent = 0;
                int groupAbsent = 0;
                int groupLate = 0;
                int count = 0;
                for (final TeacherLesson lesson in recordedLessons) {
                  if (lesson.groupId != group.id) continue;
                  count += 1;
                  groupPresent += lesson.presentCount;
                  groupAbsent += lesson.absentCount;
                  groupLate += lesson.lateCount;
                }
                final int groupMarked = groupPresent + groupAbsent + groupLate;
                return _GroupStat(
                  group: group,
                  lessonsCount: count,
                  present: groupPresent,
                  absent: groupAbsent,
                  late: groupLate,
                  rate: groupMarked > 0
                      ? ((groupPresent / groupMarked) * 100).round()
                      : 0,
                );
              }).toList()..sort(
                (_GroupStat a, _GroupStat b) =>
                    b.lessonsCount.compareTo(a.lessonsCount),
              );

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
                            icon: Icons.description_outlined,
                            label: TeacherStrings.statRecorded,
                            value: '${filtered.length}',
                            hint: TeacherStrings.recordedOutOf.replaceAll(
                              '{count}',
                              '${widget.workspace.lessons.length}',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TeacherStatTile(
                            icon: Icons.fact_check_rounded,
                            label: TeacherStrings.statAttendanceRate,
                            value: '$rate%',
                            hint: TeacherStrings.attendanceRateHint,
                            foreground: TeacherTones.successFg,
                            background: TeacherTones.successBg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TeacherStatTile(
                            icon: Icons.check_circle_outline_rounded,
                            label: TeacherStrings.statPresent,
                            value: '$present',
                            foreground: TeacherTones.successFg,
                            background: TeacherTones.successBg,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TeacherStatTile(
                            icon: Icons.cancel_outlined,
                            label: TeacherStrings.statAbsent,
                            value: '$absent',
                            hint: TeacherStrings.withLateCount.replaceAll(
                              '{count}',
                              '$late',
                            ),
                            foreground: TeacherTones.dangerFg,
                            background: TeacherTones.dangerBg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const TeacherSectionHeader(
                      title: TeacherStrings.groupBreakdown,
                      subtitle: TeacherStrings.groupBreakdownHint,
                    ),
                    const SizedBox(height: 8),
                    if (groupStats.isEmpty)
                      const TeacherEmptyState(
                        icon: Icons.groups_outlined,
                        title: TeacherStrings.noGroups,
                        message: TeacherStrings.noGroupBreakdown,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      )
                    else
                      for (final _GroupStat stat in groupStats)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _GroupStatCard(stat: stat),
                        ),
                    const SizedBox(height: 12),
                    const TeacherSectionHeader(
                      title: TeacherStrings.lessonReports,
                      subtitle: TeacherStrings.lessonReportsHint,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 34,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: <Widget>[
                          TeacherChip(
                            label:
                                '${TeacherStrings.allGroupsLabel} (${recordedLessons.length})',
                            selected: groupFilter == 'all',
                            onTap: () => _groupFilter.value = 'all',
                          ),
                          for (final TeacherGroup group
                              in widget.workspace.groups) ...<Widget>[
                            const SizedBox(width: 6),
                            TeacherChip(
                              label:
                                  '${group.name.trim().isEmpty ? 'مجموعة' : group.name.trim()}'
                                  ' (${recordedLessons.where((TeacherLesson lesson) => lesson.groupId == group.id).length})',
                              selected: groupFilter == group.id,
                              onTap: () => _groupFilter.value = group.id,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (filtered.isEmpty)
                const SliverToBoxAdapter(
                  child: TeacherEmptyState(
                    icon: Icons.description_outlined,
                    title: TeacherStrings.noRecordedTitle,
                    message: TeacherStrings.noRecordedMessage,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: filtered.length,
                    itemBuilder: (BuildContext context, int index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _LessonReportCard(lesson: filtered[index]),
                      );
                    },
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 22)),
            ],
          );
        },
      ),
    );
  }
}

class _GroupStat {
  const _GroupStat({
    required this.group,
    required this.lessonsCount,
    required this.present,
    required this.absent,
    required this.late,
    required this.rate,
  });

  final TeacherGroup group;
  final int lessonsCount;
  final int present;
  final int absent;
  final int late;
  final int rate;
}

class _GroupStatCard extends StatelessWidget {
  const _GroupStatCard({required this.stat});

  final _GroupStat stat;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = stat.rate >= 80
        ? (TeacherTones.successFg, TeacherTones.successBg)
        : (stat.rate >= 50
              ? (TeacherTones.warningFg, TeacherTones.warningBg)
              : (TeacherTones.dangerFg, TeacherTones.dangerBg));

    return TeacherCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      stat.group.name.trim().isEmpty
                          ? 'مجموعة'
                          : stat.group.name.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TeacherText.cardTitle.copyWith(fontSize: 12.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${stat.group.subject.trim().isEmpty ? '—' : stat.group.subject.trim()}'
                      ' • ${stat.lessonsCount} ${TeacherStrings.lessonsCountSuffix}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TeacherText.small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TeacherBadge(
                label: '${stat.rate}%',
                foreground: fg,
                background: bg,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: stat.rate / 100,
              minHeight: 5,
              backgroundColor: TeacherTones.neutralBg,
              color: fg,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${TeacherStrings.statPresent}: ${stat.present}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: TeacherTones.successFg,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${TeacherStrings.statAbsent}: ${stat.absent}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: TeacherTones.dangerFg,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${TeacherStrings.statusLate}: ${stat.late}',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: TeacherTones.warningFg,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LessonReportCard extends StatelessWidget {
  const _LessonReportCard({required this.lesson});

  final TeacherLesson lesson;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      if (lesson.subject.trim().isNotEmpty) lesson.subject.trim(),
      TeacherFormatters.formatDate(lesson.dateString),
      TeacherFormatters.formatTimeRange(lesson.startTime, lesson.endTime),
    ].join(' • ');

    return TeacherCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                      style: TeacherText.cardTitle.copyWith(fontSize: 12.5),
                    ),
                    const SizedBox(height: 2),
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
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: <Widget>[
              TeacherBadge(
                label: '${TeacherStrings.statusPresent} ${lesson.presentCount}',
                foreground: TeacherTones.successFg,
                background: TeacherTones.successBg,
              ),
              TeacherBadge(
                label: '${TeacherStrings.statusAbsent} ${lesson.absentCount}',
                foreground: TeacherTones.dangerFg,
                background: TeacherTones.dangerBg,
              ),
              TeacherBadge(
                label: '${TeacherStrings.statusLate} ${lesson.lateCount}',
                foreground: TeacherTones.warningFg,
                background: TeacherTones.warningBg,
              ),
            ],
          ),
          if (lesson.notes.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 7),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.sticky_note_2_outlined,
                    size: 13,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    lesson.notes.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TeacherText.small.copyWith(color: AppColors.body),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
