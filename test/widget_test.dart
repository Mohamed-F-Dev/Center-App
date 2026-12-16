import 'package:academy_management_system/core/constants/app_colors.dart';
import 'package:academy_management_system/core/constants/app_theme.dart';
import 'package:academy_management_system/core/routing/app_router.dart';
import 'package:academy_management_system/core/routing/app_routes.dart';
import 'package:academy_management_system/core/utils/student_formatters.dart';
import 'package:academy_management_system/core/utils/teacher_formatters.dart';
import 'package:academy_management_system/features/auth/data/models/auth_user.dart';
import 'package:academy_management_system/features/onboarding/presentation/onboarding_content.dart';
import 'package:academy_management_system/features/student/data/models/student_models.dart';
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
      expect(
        AppRouter.onGenerateRoute(
          const RouteSettings(name: AppRoutes.studentHome),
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

  group('student portal', () {
    test('normalizes billing months and formats money/time', () {
      expect(StudentFormatters.normalizeBillingMonth('ديسمبر 2026'), '2026-12');
      expect(StudentFormatters.normalizeBillingMonth('May 2026'), '2026-05');
      expect(StudentFormatters.normalizeBillingMonth('2026-03'), '2026-03');
      expect(StudentFormatters.normalizeBillingMonth('03/2026'), '2026-03');
      expect(StudentFormatters.normalizeBillingMonth('مايو ٢٠٢٦'), '2026-05');
      expect(StudentFormatters.displayBillingMonth('2026-12'), 'ديسمبر 2026');
      expect(StudentFormatters.formatCurrency(1250), '1,250 ج.م');
      expect(StudentFormatters.formatMinutes(840), '2:00 م');
      expect(StudentFormatters.formatTimeRange(960, 1080), '4:00 م - 6:00 م');
      final DateTime now = DateTime(2026, 12, 16);
      expect(
        StudentFormatters.relativeDateLabel('2026-12-16', now: now),
        'اليوم',
      );
      expect(
        StudentFormatters.relativeDateLabel('2026-12-17', now: now),
        'غداً',
      );
    });

    test('computes attendance stats, dues and upcoming lessons', () {
      StudentLesson lesson({
        required String id,
        required String date,
        required int start,
        StudentLessonStatus status = StudentLessonStatus.scheduled,
      }) {
        return StudentLesson(
          id: id,
          groupId: 'g1',
          groupName: 'مجموعة',
          subject: 'رياضيات',
          teacherName: '',
          dateString: date,
          dayOfWeek: 'wednesday',
          startTime: start,
          endTime: start + 60,
          location: '',
          status: status,
          isAttendanceRecorded: false,
          presentCount: 0,
          absentCount: 0,
          lateCount: 0,
          notes: '',
        );
      }

      StudentAttendanceRecord record({
        required String id,
        required String lessonId,
        required StudentAttendanceStatus status,
        String notes = '',
      }) {
        return StudentAttendanceRecord(
          id: id,
          lessonId: lessonId,
          groupId: 'g1',
          groupName: 'مجموعة',
          studentId: 's1',
          studentName: 'طالب',
          status: status,
          date: '2026-12-16',
          notes: notes,
        );
      }

      StudentPayment payment({
        required String id,
        required String groupId,
        required double required,
        required double paid,
      }) {
        return StudentPayment(
          id: id,
          studentId: 's1',
          studentName: 'طالب',
          groupId: groupId,
          groupName: '',
          month: 'ديسمبر 2026',
          monthKey: '2026-12',
          requiredAmount: required,
          paidAmount: paid,
          method: '',
          date: '',
          notes: '',
        );
      }

      const List<StudentGroup> groups = <StudentGroup>[
        StudentGroup(
          id: 'g1',
          name: 'مجموعة 1',
          subject: 'رياضيات',
          location: '',
          workingDays: <StudentWorkingDay>[],
          capacity: 20,
          fee: 400,
          legacySchedule: '',
        ),
        StudentGroup(
          id: 'g2',
          name: 'مجموعة 2',
          subject: 'جبر',
          location: '',
          workingDays: <StudentWorkingDay>[],
          capacity: 20,
          fee: 350,
          legacySchedule: '',
        ),
      ];

      final StudentWorkspace workspace = StudentWorkspace(
        context: const StudentContext(
          uid: 'u1',
          academyId: 'a1',
          studentId: 's1',
        ),
        student: const StudentInfo(
          id: 's1',
          uid: 'u1',
          name: 'طالب',
          studentNumber: 'ST-1',
          studentCode: 'ST-1',
          authEmail: '',
          phone: '',
          guardian: '',
          guardianPhone: '',
          parentPhone: '',
          address: '',
          birthDate: '',
          gender: '',
          countryName: '',
          status: 'active',
          balance: 0,
          groupIds: <String>['g1', 'g2'],
        ),
        academy: const StudentAcademy(
          id: 'a1',
          name: 'سنتر',
          logoUrl: '',
          phone: '',
          address: '',
          status: 'active',
          subscriptionStatus: 'active',
          manualSuspension: false,
        ),
        groups: groups,
        lessons: <StudentLesson>[
          lesson(id: 'past', date: '2026-12-16', start: 540),
          lesson(id: 'next', date: '2026-12-16', start: 720),
          lesson(
            id: 'cancelled',
            date: '2026-12-16',
            start: 780,
            status: StudentLessonStatus.cancelled,
          ),
          lesson(id: 'future', date: '2026-12-17', start: 600),
        ],
        attendance: <StudentAttendanceRecord>[
          record(
            id: 'a1',
            lessonId: 'past',
            status: StudentAttendanceStatus.present,
            notes: 'ملاحظة قديمة',
          ),
          record(
            id: 'a2',
            lessonId: 'next',
            status: StudentAttendanceStatus.present,
            notes: 'ملاحظة جديدة',
          ),
          record(
            id: 'a3',
            lessonId: 'future',
            status: StudentAttendanceStatus.absent,
          ),
          record(
            id: 'a4',
            lessonId: 'cancelled',
            status: StudentAttendanceStatus.late,
          ),
          record(
            id: 'a5',
            lessonId: 'not-recorded',
            status: StudentAttendanceStatus.notRecorded,
          ),
        ],
        payments: <StudentPayment>[
          payment(id: 'p1', groupId: 'g1', required: 400, paid: 250),
          payment(id: 'p2', groupId: 'g2', required: 350, paid: 350),
        ],
        blocked: false,
        blockedMessage: '',
      );

      final StudentAttendanceStats stats = workspace.attendanceStats;
      expect(stats.present, 2);
      expect(stats.absent, 1);
      expect(stats.late, 1);
      expect(stats.totalRecorded, 4);
      expect(stats.rateRounded, 50);
      expect(workspace.teacherNotes, hasLength(2));
      expect(workspace.teacherNotes.first.notes, 'ملاحظة جديدة');

      final DateTime now = DateTime(2026, 12, 16, 10);
      expect(
        workspace.upcomingLessons(now: now).map((StudentLesson l) => l.id),
        <String>['next', 'cancelled', 'future'],
      );
      expect(workspace.nextLesson(now: now)?.id, 'next');

      final StudentMonthDues dues = workspace.monthDuesFor('2026-12');
      expect(dues.requiredTotal, 750);
      expect(dues.paidTotal, 600);
      expect(dues.remainingTotal, 150);
      expect(dues.status, StudentPaymentStatus.partial);
      expect(dues.groups, hasLength(2));
      expect(dues.groups[0].status, StudentPaymentStatus.partial);
      expect(dues.groups[1].status, StudentPaymentStatus.paid);
      expect(workspace.totalPaidAllTime, 600);
    });
  });
}
