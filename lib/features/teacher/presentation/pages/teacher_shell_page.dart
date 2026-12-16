import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../data/models/teacher_models.dart';
import '../cubit/teacher_notifications_cubit.dart';
import '../cubit/teacher_workspace_cubit.dart';
import '../cubit/teacher_workspace_state.dart';
import '../widgets/teacher_account_tab.dart';
import '../widgets/teacher_attendance_tab.dart';
import '../widgets/teacher_bottom_nav.dart';
import '../widgets/teacher_schedule_tab.dart';
import '../widgets/teacher_students_tab.dart';
import '../widgets/teacher_today_tab.dart';
import '../widgets/teacher_top_bar.dart';
import '../widgets/teacher_ui.dart';
import 'teacher_notifications_page.dart';
import 'teacher_reports_page.dart';

/// Entry point for the teacher workspace (authenticated teacher role).
class TeacherShellPage extends StatelessWidget {
  const TeacherShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<TeacherWorkspaceCubit>(
          create: (BuildContext context) => sl<TeacherWorkspaceCubit>()..load(),
        ),
        BlocProvider<AuthCubit>(
          create: (BuildContext context) => sl<AuthCubit>(),
        ),
      ],
      child: const _TeacherShellView(),
    );
  }
}

class _TeacherShellView extends StatelessWidget {
  const _TeacherShellView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (AuthState previous, AuthState current) =>
          current.isUnauthenticated && previous.status != current.status,
      listener: (BuildContext context, AuthState state) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.login,
          (Route<dynamic> route) => false,
        );
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.surface,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: BlocBuilder<TeacherWorkspaceCubit, TeacherWorkspaceState>(
          builder: (BuildContext context, TeacherWorkspaceState state) {
            final TeacherWorkspace? workspace = state.workspace;
            if (state.isLoading && workspace == null) {
              return const Scaffold(
                backgroundColor: AppColors.scaffold,
                body: SafeArea(
                  child: TeacherLoadingView(label: TeacherStrings.loading),
                ),
              );
            }
            if (workspace == null) {
              return _ShellMessageScaffold(
                child: TeacherAccessPanel(
                  title: TeacherStrings.loadFailed,
                  message: state.errorMessage ?? TeacherStrings.loadFailedHint,
                  icon: Icons.cloud_off_rounded,
                  onRetry: () => context.read<TeacherWorkspaceCubit>().load(),
                  onLogout: () => context.read<AuthCubit>().signOut(),
                ),
              );
            }
            if (workspace.blocked) {
              return _ShellMessageScaffold(
                child: TeacherAccessPanel(
                  title: TeacherStrings.accessBlocked,
                  message: workspace.blockedMessage,
                  retrying: state.refreshing,
                  onRetry: () =>
                      context.read<TeacherWorkspaceCubit>().refresh(),
                  onLogout: () => context.read<AuthCubit>().signOut(),
                ),
              );
            }
            return BlocProvider<TeacherNotificationsCubit>(
              create: (BuildContext context) => sl<TeacherNotificationsCubit>()
                ..watch(
                  academyId: workspace.context.academyId,
                  teacherUid: workspace.context.uid,
                ),
              child: _TeacherShellContent(workspace: workspace),
            );
          },
        ),
      ),
    );
  }
}

class _ShellMessageScaffold extends StatelessWidget {
  const _ShellMessageScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(child: child),
    );
  }
}

class _TeacherShellContent extends StatefulWidget {
  const _TeacherShellContent({required this.workspace});

  final TeacherWorkspace workspace;

  @override
  State<_TeacherShellContent> createState() => _TeacherShellContentState();
}

class _TeacherShellContentState extends State<_TeacherShellContent> {
  final ValueNotifier<int> _tabIndex = ValueNotifier<int>(0);
  final ValueNotifier<String> _studentsGroupFilter = ValueNotifier<String>(
    'all',
  );
  final ValueNotifier<String> _attendanceLessonId = ValueNotifier<String>('');

  @override
  void dispose() {
    _tabIndex.dispose();
    _studentsGroupFilter.dispose();
    _attendanceLessonId.dispose();
    super.dispose();
  }

  void _openAttendance(String lessonId) {
    _attendanceLessonId.value = lessonId;
    _tabIndex.value = 1;
  }

  void _openStudents(String groupId) {
    _studentsGroupFilter.value = groupId;
    _tabIndex.value = 2;
  }

  void _openSchedule() => _tabIndex.value = 3;

  void _openReports() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            TeacherReportsPage(workspace: widget.workspace),
      ),
    );
  }

  void _openNotifications() {
    final TeacherNotificationsCubit cubit = context
        .read<TeacherNotificationsCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            BlocProvider<TeacherNotificationsCubit>.value(
              value: cubit,
              child: const TeacherNotificationsPage(),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _tabIndex,
      builder: (BuildContext context, int tabIndex, Widget? _) {
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                TeacherTopBar(
                  teacher: widget.workspace.teacher,
                  academyName: widget.workspace.academy.displayName,
                  tabIndex: tabIndex,
                  onAvatarTap: () => _tabIndex.value = 4,
                  onBellTap: _openNotifications,
                ),
                Expanded(
                  child: IndexedStack(
                    index: tabIndex,
                    children: <Widget>[
                      TeacherTodayTab(
                        workspace: widget.workspace,
                        onOpenAttendance: _openAttendance,
                        onOpenStudents: _openStudents,
                        onOpenSchedule: _openSchedule,
                        onOpenReports: _openReports,
                      ),
                      TeacherAttendanceTab(
                        workspace: widget.workspace,
                        lessonIdNotifier: _attendanceLessonId,
                      ),
                      TeacherStudentsTab(
                        workspace: widget.workspace,
                        groupFilter: _studentsGroupFilter,
                      ),
                      TeacherScheduleTab(
                        workspace: widget.workspace,
                        onOpenAttendance: _openAttendance,
                        onOpenStudents: _openStudents,
                      ),
                      TeacherAccountTab(workspace: widget.workspace),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: TeacherBottomNav(
            currentIndex: tabIndex,
            onSelected: (int index) => _tabIndex.value = index,
          ),
        );
      },
    );
  }
}
