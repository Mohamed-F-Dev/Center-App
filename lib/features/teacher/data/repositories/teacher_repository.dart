import 'dart:typed_data';

import '../datasources/firebase_teacher_data_source.dart';
import '../models/teacher_models.dart';

/// Data boundary for the teacher workspace feature.
class TeacherRepository {
  const TeacherRepository(this._dataSource);

  final FirebaseTeacherDataSource _dataSource;

  Future<TeacherWorkspace> loadWorkspace() => _dataSource.loadWorkspace();

  Future<TeacherLessonRoster> loadLessonRoster(
    TeacherContext context,
    TeacherLesson lesson,
  ) => _dataSource.loadLessonRoster(context, lesson);

  Future<void> saveLessonAttendance({
    required TeacherContext context,
    required TeacherLesson lesson,
    required List<TeacherAttendanceDraftRow> rows,
    required String lessonNotes,
  }) => _dataSource.saveLessonAttendance(
    context: context,
    lesson: lesson,
    rows: rows,
    lessonNotes: lessonNotes,
  );

  Future<void> saveStudentFollowUpNote({
    required TeacherContext context,
    required TeacherLesson lesson,
    required TeacherStudent student,
    required String notes,
  }) => _dataSource.saveStudentFollowUpNote(
    context: context,
    lesson: lesson,
    student: student,
    notes: notes,
  );

  Future<List<TeacherAttendanceRecord>> listStudentAttendance({
    required TeacherContext context,
    required String studentId,
    required Set<String> teacherLessonIds,
  }) => _dataSource.listStudentAttendance(
    context: context,
    studentId: studentId,
    teacherLessonIds: teacherLessonIds,
  );

  Future<UpdatedTeacherProfile> updateTeacherProfile({
    required TeacherContext context,
    required String name,
    required String phone,
    required String address,
    required String specialty,
    Uint8List? photoBytes,
    String? photoFileName,
    bool removePhoto = false,
  }) => _dataSource.updateTeacherProfile(
    context: context,
    name: name,
    phone: phone,
    address: address,
    specialty: specialty,
    photoBytes: photoBytes,
    photoFileName: photoFileName,
    removePhoto: removePhoto,
  );

  Stream<List<TeacherNotification>> watchTeacherNotifications({
    required String academyId,
    required String teacherUid,
  }) => _dataSource.watchTeacherNotifications(
    academyId: academyId,
    teacherUid: teacherUid,
  );

  Future<void> markNotificationRead({
    required String academyId,
    required String notificationId,
  }) => _dataSource.markNotificationRead(
    academyId: academyId,
    notificationId: notificationId,
  );

  Future<void> markNotificationsRead({
    required String academyId,
    required List<String> notificationIds,
  }) => _dataSource.markNotificationsRead(
    academyId: academyId,
    notificationIds: notificationIds,
  );

  Future<void> deleteNotification({
    required String academyId,
    required String notificationId,
  }) => _dataSource.deleteNotification(
    academyId: academyId,
    notificationId: notificationId,
  );
}
