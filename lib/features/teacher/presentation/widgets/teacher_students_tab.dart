import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../data/models/teacher_models.dart';
import 'teacher_student_details_sheet.dart';
import 'teacher_ui.dart';

/// Students tab: searchable, group-filtered list of the teacher's students
/// with a compact details sheet.
class TeacherStudentsTab extends StatefulWidget {
  const TeacherStudentsTab({
    super.key,
    required this.workspace,
    required this.groupFilter,
  });

  final TeacherWorkspace workspace;
  final ValueNotifier<String> groupFilter;

  @override
  State<TeacherStudentsTab> createState() => _TeacherStudentsTabState();
}

class _TeacherStudentsTabState extends State<TeacherStudentsTab> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _query = ValueNotifier<String>('');

  @override
  void dispose() {
    _searchController.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TeacherWorkspace workspace = widget.workspace;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TeacherSearchField(
            controller: _searchController,
            hint: TeacherStrings.searchStudentsHint,
            onChanged: (String value) =>
                _query.value = value.trim().toLowerCase(),
          ),
        ),
        SizedBox(
          height: 34,
          child: ValueListenableBuilder<String>(
            valueListenable: widget.groupFilter,
            builder: (BuildContext context, String selected, Widget? _) {
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: <Widget>[
                  TeacherChip(
                    label:
                        '${TeacherStrings.allStudents} (${workspace.students.length})',
                    selected: selected == 'all',
                    onTap: () => widget.groupFilter.value = 'all',
                  ),
                  for (final TeacherGroup group
                      in workspace.groups) ...<Widget>[
                    const SizedBox(width: 6),
                    TeacherChip(
                      label:
                          '${group.name.trim().isEmpty ? 'مجموعة' : group.name.trim()}'
                          ' (${workspace.studentsInGroup(group.id)})',
                      selected: selected == group.id,
                      onTap: () => widget.groupFilter.value = group.id,
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: widget.groupFilter,
            builder: (BuildContext context, String groupId, Widget? _) {
              return ValueListenableBuilder<String>(
                valueListenable: _query,
                builder: (BuildContext context, String query, Widget? _) {
                  return _buildList(context, workspace, groupId, query);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildList(
    BuildContext context,
    TeacherWorkspace workspace,
    String groupId,
    String query,
  ) {
    if (workspace.students.isEmpty) {
      return const TeacherEmptyState(
        icon: Icons.people_outline_rounded,
        title: TeacherStrings.noStudentsTitle,
        message: TeacherStrings.noStudentsMessage,
      );
    }

    final List<TeacherStudent> visible = workspace.students.where((
      TeacherStudent student,
    ) {
      if (groupId != 'all' && !student.groupIds.contains(groupId)) {
        return false;
      }
      if (query.isEmpty) return true;
      final String text =
          '${student.name} ${student.phone} ${student.studentNumber} '
                  '${student.guardian} ${student.guardianPhone}'
              .toLowerCase();
      return text.contains(query);
    }).toList();

    if (visible.isEmpty) {
      return const TeacherEmptyState(
        icon: Icons.search_off_rounded,
        title: TeacherStrings.noResults,
        message: TeacherStrings.noResultsMessage,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: visible.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final TeacherStudent student = visible[index];
        return _StudentCard(
          workspace: workspace,
          student: student,
          onTap: () {
            FocusScope.of(context).unfocus();
            showTeacherStudentDetailsSheet(
              context,
              workspace: workspace,
              student: student,
            );
          },
        );
      },
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.workspace,
    required this.student,
    required this.onTap,
  });

  final TeacherWorkspace workspace;
  final TeacherStudent student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      if (student.studentNumber.trim().isNotEmpty) student.studentNumber.trim(),
      if (student.phone.trim().isNotEmpty) student.phone.trim(),
      if (student.guardian.trim().isNotEmpty) student.guardian.trim(),
    ].join(' • ');
    final String groups = workspace.groupNamesOf(student);

    return TeacherCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(11, 9, 9, 9),
      child: Row(
        children: <Widget>[
          TeacherAvatar(name: student.name),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        student.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TeacherText.cardTitle.copyWith(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StudentStatusChip(status: student.status),
                  ],
                ),
                if (meta.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TeacherText.small,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  groups.isEmpty ? '—' : groups,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 3),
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
