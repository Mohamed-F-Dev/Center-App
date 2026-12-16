import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../data/models/teacher_models.dart';
import '../cubit/teacher_notifications_cubit.dart';
import 'teacher_ui.dart';

/// Compact workspace top bar: avatar, contextual greeting/title, academy and
/// the notifications bell with an unread badge.
class TeacherTopBar extends StatelessWidget {
  const TeacherTopBar({
    super.key,
    required this.teacher,
    required this.academyName,
    required this.tabIndex,
    required this.onAvatarTap,
    required this.onBellTap,
  });

  final TeacherInfo teacher;
  final String academyName;
  final int tabIndex;
  final VoidCallback onAvatarTap;
  final VoidCallback onBellTap;

  static const List<String> _tabTitles = <String>[
    TeacherStrings.navToday,
    TeacherStrings.navAttendance,
    TeacherStrings.navStudents,
    TeacherStrings.navSchedule,
    TeacherStrings.navAccount,
  ];

  String get _firstName {
    final String name = teacher.displayName.trim();
    if (name.isEmpty) return TeacherStrings.teacherFallback;
    return name.split(RegExp(r'\s+')).first;
  }

  String get _title {
    if (tabIndex == 0) {
      return '${TeacherFormatters.greetingFor(DateTime.now())}، $_firstName';
    }
    return _tabTitles[tabIndex.clamp(0, _tabTitles.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    final String subtitle = tabIndex == 0
        ? (academyName.trim().isEmpty ? TeacherStrings.workspace : academyName)
        : '${academyName.trim().isEmpty ? TeacherStrings.workspace : academyName}'
              ' • ${TeacherStrings.workspace}';

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 6),
      child: Row(
        children: <Widget>[
          Semantics(
            button: true,
            label: TeacherStrings.navAccount,
            child: GestureDetector(
              onTap: onAvatarTap,
              child: TeacherAvatar(
                name: teacher.displayName,
                photoUrl: teacher.photoUrl,
                size: 36,
              ),
            ),
          ),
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
                  subtitle,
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
          BlocBuilder<TeacherNotificationsCubit, TeacherNotificationsState>(
            buildWhen: (
              TeacherNotificationsState previous,
              TeacherNotificationsState current,
            ) => previous.unreadCount != current.unreadCount,
            builder: (BuildContext context, TeacherNotificationsState state) {
              return TeacherIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: TeacherStrings.notificationsBell,
                badgeCount: state.unreadCount,
                onTap: onBellTap,
              );
            },
          ),
        ],
      ),
    );
  }
}
