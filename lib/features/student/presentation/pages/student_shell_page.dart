import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../data/models/student_models.dart';
import '../cubit/student_workspace_cubit.dart';
import '../widgets/student_account_tab.dart';
import '../widgets/student_attendance_tab.dart';
import '../widgets/student_bottom_nav.dart';
import '../widgets/student_finance_tab.dart';
import '../widgets/student_home_tab.dart';
import '../widgets/student_schedule_tab.dart';
import '../widgets/student_top_bar.dart';
import '../widgets/student_ui.dart';

/// Entry point for the parent/student portal (role: student / parent).
class StudentShellPage extends StatelessWidget {
  const StudentShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<StudentWorkspaceCubit>(
          create: (BuildContext context) => sl<StudentWorkspaceCubit>()..load(),
        ),
        BlocProvider<AuthCubit>(
          create: (BuildContext context) => sl<AuthCubit>(),
        ),
      ],
      child: const _StudentShellView(),
    );
  }
}

class _StudentShellView extends StatelessWidget {
  const _StudentShellView();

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
        child: BlocBuilder<StudentWorkspaceCubit, StudentWorkspaceState>(
          builder: (BuildContext context, StudentWorkspaceState state) {
            final StudentWorkspace? workspace = state.workspace;
            if (state.isLoading && workspace == null) {
              return const Scaffold(
                backgroundColor: AppColors.scaffold,
                body: SafeArea(
                  child: StudentLoadingView(label: StudentStrings.loading),
                ),
              );
            }
            if (workspace == null) {
              return _ShellMessageScaffold(
                child: StudentAccessPanel(
                  title: StudentStrings.loadFailed,
                  message: state.errorMessage ?? StudentStrings.loadFailedHint,
                  icon: Icons.cloud_off_rounded,
                  onRetry: () => context.read<StudentWorkspaceCubit>().load(),
                  onLogout: () => context.read<AuthCubit>().signOut(),
                ),
              );
            }
            if (workspace.blocked) {
              return _ShellMessageScaffold(
                child: StudentAccessPanel(
                  title: StudentStrings.accessBlocked,
                  message: workspace.blockedMessage,
                  retrying: state.refreshing,
                  onRetry: () =>
                      context.read<StudentWorkspaceCubit>().refresh(),
                  onLogout: () => context.read<AuthCubit>().signOut(),
                ),
              );
            }
            return _StudentShellContent(workspace: workspace);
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

class _StudentShellContent extends StatefulWidget {
  const _StudentShellContent({required this.workspace});

  final StudentWorkspace workspace;

  @override
  State<_StudentShellContent> createState() => _StudentShellContentState();
}

class _StudentShellContentState extends State<_StudentShellContent> {
  final ValueNotifier<int> _tabIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _tabIndex.dispose();
    super.dispose();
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
                StudentTopBar(
                  student: widget.workspace.student,
                  academyName: widget.workspace.academy.displayName,
                  tabIndex: tabIndex,
                ),
                Expanded(
                  child: IndexedStack(
                    index: tabIndex,
                    children: <Widget>[
                      StudentHomeTab(
                        workspace: widget.workspace,
                        onOpenAttendance: () => _tabIndex.value = 1,
                        onOpenSchedule: () => _tabIndex.value = 2,
                        onOpenFinance: () => _tabIndex.value = 3,
                      ),
                      StudentAttendanceTab(workspace: widget.workspace),
                      StudentScheduleTab(workspace: widget.workspace),
                      StudentFinanceTab(workspace: widget.workspace),
                      StudentAccountTab(workspace: widget.workspace),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: StudentBottomNav(
            currentIndex: tabIndex,
            onSelected: (int index) => _tabIndex.value = index,
          ),
        );
      },
    );
  }
}
