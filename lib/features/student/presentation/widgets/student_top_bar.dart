import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';
import '../../data/models/student_models.dart';
import '../cubit/student_workspace_cubit.dart';
import 'student_ui.dart';

/// Compact portal top bar: avatar, contextual greeting/title, student code +
/// academy subtitle, and a refresh action with busy feedback.
class StudentTopBar extends StatelessWidget {
  const StudentTopBar({
    super.key,
    required this.student,
    required this.academyName,
    required this.tabIndex,
  });

  final StudentInfo student;
  final String academyName;
  final int tabIndex;

  static const List<String> _tabTitles = <String>[
    StudentStrings.navHome,
    StudentStrings.navAttendance,
    StudentStrings.navSchedule,
    StudentStrings.navFinance,
    StudentStrings.navAccount,
  ];

  String get _firstName {
    final String name = student.displayName.trim();
    if (name.isEmpty) return StudentStrings.studentFallback;
    return name.split(RegExp(r'\s+')).first;
  }

  String get _title {
    if (tabIndex == 0) {
      return '${StudentFormatters.greetingFor(DateTime.now())}، $_firstName';
    }
    return _tabTitles[tabIndex.clamp(0, _tabTitles.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    final String subtitle = <String>[
      if (student.displayCode.trim().isNotEmpty) student.displayCode.trim(),
      if (academyName.trim().isNotEmpty) academyName.trim(),
    ].join(' • ');

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 6),
      child: Row(
        children: <Widget>[
          StudentAvatar(name: student.displayName, size: 36),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.35,
                  ),
                ),
                Text(
                  subtitle.isEmpty ? StudentStrings.workspace : subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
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
          const SizedBox(width: 8),
          BlocBuilder<StudentWorkspaceCubit, StudentWorkspaceState>(
            buildWhen: (
              StudentWorkspaceState previous,
              StudentWorkspaceState current,
            ) => previous.refreshing != current.refreshing,
            builder: (BuildContext context, StudentWorkspaceState state) {
              return StudentIconButton(
                icon: Icons.refresh_rounded,
                tooltip: StudentStrings.refresh,
                busy: state.refreshing,
                onTap: () => context.read<StudentWorkspaceCubit>().refresh(),
              );
            },
          ),
        ],
      ),
    );
  }
}
