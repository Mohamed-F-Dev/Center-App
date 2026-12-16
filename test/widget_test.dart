import 'package:academy_management_system/core/constants/app_colors.dart';
import 'package:academy_management_system/core/constants/app_theme.dart';
import 'package:academy_management_system/core/routing/app_router.dart';
import 'package:academy_management_system/core/routing/app_routes.dart';
import 'package:academy_management_system/core/utils/teacher_formatters.dart';
import 'package:academy_management_system/features/auth/data/models/auth_user.dart';
import 'package:academy_management_system/features/onboarding/presentation/onboarding_content.dart';
import 'package:academy_management_system/features/teacher/data/models/teacher_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('brand theme', () {
    test('uses Cairo and the brand primary color', () {
      final ThemeData theme = AppTheme.light;

      expect(AppTheme.fontFamily, 'Cairo');
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.scaffoldBackgroundColor, AppColors.canvas);
    });
  });

  group('router', () {
    test('resolves known routes', () {
      expect(
        AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.splash)),
        isA<Route<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(
          const RouteSettings(name: AppRoutes.onboarding),
        ),
        isA<Route<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.login)),
        isA<Route<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.home)),
        isA<Route<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(
          const RouteSettings(name: AppRoutes.teacherHome),
        ),
        isA<Route<dynamic>>(),
      );
    });

    test('falls back to the unknown-route page', () {
      final Route<dynamic> route = AppRouter.onGenerateRoute(
        const RouteSettings(name: '/missing'),
      );

      expect(route, isA<Route<dynamic>>());
    });
  });

  group('onboarding content', () {
    test('has three Arabic pages with titles and subtitles', () {
      expect(OnboardingContent.pages, hasLength(3));
      for (final OnboardingContent page in OnboardingContent.pages) {
        expect(page.title.trim(), isNotEmpty);
        expect(page.subtitle.trim(), isNotEmpty);
      }
    });
  });

  group('auth roles', () {
    test('maps teacher and parent/student profiles from Firestore', () {
      expect(AuthRole.fromFirestore('teacher'), AuthRole.teacher);
      expect(AuthRole.fromFirestore('student'), AuthRole.student);
      expect(AuthRole.fromFirestore('parent'), AuthRole.student);
      expect(AuthRole.fromFirestore('admin'), isNull);
      expect(AuthRole.fromStored('teacher'), AuthRole.teacher);
      expect(AuthRole.fromStored('student'), AuthRole.student);
      expect(AuthRole.fromStored(''), isNull);
    });
  });

  group('teacher workspace', () {
    test('maps lesson and attendance statuses', () {
      expect(
        TeacherLessonStatus.fromValue('inProgress'),
        TeacherLessonStatus.inProgress,
      );
      expect(
        TeacherLessonStatus.fromValue('completed'),
        TeacherLessonStatus.completed,
      );
      expect(
        TeacherLessonStatus.fromValue('cancelled'),
        TeacherLessonStatus.cancelled,
      );
      expect(
        TeacherLessonStatus.fromValue('holiday'),
        TeacherLessonStatus.holiday,
      );
      expect(TeacherLessonStatus.scheduled.isEditable, isTrue);
      expect(TeacherLessonStatus.inProgress.isEditable, isTrue);
      expect(TeacherLessonStatus.completed.isEditable, isFalse);
      expect(
        TeacherAttendanceStatus.fromValue('present'),
        TeacherAttendanceStatus.present,
      );
      expect(
        TeacherAttendanceStatus.fromValue('unknown'),
        TeacherAttendanceStatus.notRecorded,
      );
    });

    test('formats times, dates and weekly schedules in Arabic', () {
      expect(TeacherFormatters.formatMinutes(540), '9:00 ص');
      expect(TeacherFormatters.formatMinutes(1080), '6:00 م');
      expect(TeacherFormatters.formatTimeRange(540, 660), '9:00 ص - 11:00 ص');
      expect(TeacherFormatters.formatDate('2026-12-16'), '16/12/2026');
      expect(TeacherFormatters.dayKeyOf(DateTime(2026, 12, 16)), 'wednesday');
      const TeacherGroup group = TeacherGroup(
        id: 'g1',
        name: 'مجموعة',
        subject: 'رياضيات',
        location: 'قاعة 1',
        workingDays: <TeacherWorkingDay>[
          TeacherWorkingDay(
            day: 'saturday',
            isAvailable: true,
            startTime: 540,
            endTime: 660,
          ),
          TeacherWorkingDay(
            day: 'sunday',
            isAvailable: false,
            startTime: 540,
            endTime: 660,
          ),
        ],
        capacity: 20,
        fee: 300,
        teacherIds: <String>['t1'],
        legacySchedule: '',
      );
      expect(
        TeacherFormatters.scheduleLabel(group),
        'السبت (9:00 ص - 11:00 ص)',
      );
    });

    test('derives today, pending and upcoming lessons', () {
      TeacherLesson lesson({
        required String id,
        required String date,
        required int start,
        TeacherLessonStatus status = TeacherLessonStatus.scheduled,
        bool recorded = false,
      }) {
        return TeacherLesson(
          id: id,
          groupId: 'g1',
          groupName: 'مجموعة',
          subject: 'رياضيات',
          dateString: date,
          dayOfWeek: 'saturday',
          startTime: start,
          endTime: start + 60,
          location: '',
          status: status,
          isAttendanceRecorded: recorded,
          presentCount: recorded ? 4 : 0,
          absentCount: recorded ? 1 : 0,
          lateCount: 0,
          notes: '',
        );
      }

      final TeacherWorkspace workspace = TeacherWorkspace(
        context: const TeacherContext(
          uid: 'u1',
          academyId: 'a1',
          teacherId: 't1',
        ),
        teacher: const TeacherInfo(
          id: 't1',
          uid: 'u1',
          name: 'مدرس',
          email: '',
          phone: '',
          specialty: '',
          address: '',
          status: 'active',
          photoUrl: '',
          photoPath: '',
        ),
        academy: const TeacherAcademy(
          id: 'a1',
          name: 'سنتر',
          logoUrl: '',
          status: 'active',
          subscriptionStatus: 'active',
          manualSuspension: false,
        ),
        groups: const <TeacherGroup>[],
        students: const <TeacherStudent>[
          TeacherStudent(
            id: 's1',
            name: 'طالب',
            studentNumber: 'ST-1',
            phone: '',
            guardian: '',
            guardianPhone: '',
            address: '',
            notes: '',
            groupIds: <String>['g1'],
            status: 'active',
          ),
        ],
        lessons: <TeacherLesson>[
          lesson(id: 'late', date: '2026-12-16', start: 600),
          lesson(
            id: 'done',
            date: '2026-12-16',
            start: 540,
            status: TeacherLessonStatus.completed,
            recorded: true,
          ),
          lesson(id: 'next', date: '2026-12-17', start: 540),
          lesson(
            id: 'cancelled',
            date: '2026-12-18',
            start: 540,
            status: TeacherLessonStatus.cancelled,
          ),
        ],
        blocked: false,
        blockedMessage: '',
      );

      expect(workspace.studentsInGroup('g1'), 1);
      expect(
        workspace
            .lessonsForDate('2026-12-16')
            .map((TeacherLesson lesson) => lesson.id),
        <String>['done', 'late'],
      );
      expect(
        workspace.pendingAttendanceLessons.map(
          (TeacherLesson lesson) => lesson.id,
        ),
        <String>['late', 'next'],
      );
      expect(
        workspace
            .upcomingLessons(now: DateTime(2026, 12, 16, 9, 30))
            .map((TeacherLesson lesson) => lesson.id),
        <String>['late', 'next', 'cancelled'],
      );
    });
  });
}
