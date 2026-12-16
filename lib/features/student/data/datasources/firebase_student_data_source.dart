import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/student_strings.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/student_formatters.dart';
import '../models/student_models.dart';

/// Firestore implementation of the read-only parent/student portal.
///
/// Loads only the signed-in student's own profile plus the groups, lessons,
/// attendance and payments that belong to that student.
class FirebaseStudentDataSource {
  FirebaseStudentDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _authOverride = firebaseAuth,
       _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  static const int _chunkSize = 30;

  FirebaseAuth get _auth {
    try {
      return _authOverride ?? FirebaseAuth.instance;
    } catch (_) {
      throw const AuthException(message: StudentStrings.sessionExpired);
    }
  }

  FirebaseFirestore get _firestore {
    try {
      return _firestoreOverride ?? FirebaseFirestore.instance;
    } catch (_) {
      throw const ServerException(message: StudentStrings.genericError);
    }
  }

  CollectionReference<Map<String, dynamic>> _groups(String academyId) =>
      _firestore.collection('academies').doc(academyId).collection('Groups');

  CollectionReference<Map<String, dynamic>> _members(String academyId) =>
      _firestore
          .collection('academies')
          .doc(academyId)
          .collection('groupMembers');

  CollectionReference<Map<String, dynamic>> _students(String academyId) =>
      _firestore.collection('academies').doc(academyId).collection('students');

  CollectionReference<Map<String, dynamic>> _lessons(String academyId) =>
      _firestore.collection('academies').doc(academyId).collection('Lessons');

  CollectionReference<Map<String, dynamic>> _attendance(String academyId) =>
      _firestore
          .collection('academies')
          .doc(academyId)
          .collection('Attendance');

  CollectionReference<Map<String, dynamic>> _payments(String academyId) =>
      _firestore.collection('academies').doc(academyId).collection('Payments');

  Future<StudentWorkspace> loadWorkspace() async {
    final StudentContext context = await _resolveContext();

    final List<DocumentSnapshot<Map<String, dynamic>>> core = await Future.wait(
      <Future<DocumentSnapshot<Map<String, dynamic>>>>[
        _students(context.academyId).doc(context.studentId).get(),
        _firestore.collection('academies').doc(context.academyId).get(),
      ],
    );
    final DocumentSnapshot<Map<String, dynamic>> studentSnapshot = core[0];
    final DocumentSnapshot<Map<String, dynamic>> academySnapshot = core[1];

    if (!studentSnapshot.exists) {
      throw const ServerException(
        message: StudentStrings.studentProfileMissing,
      );
    }
    if (!academySnapshot.exists) {
      throw const ServerException(message: StudentStrings.academyMissing);
    }

    final StudentInfo student = _mapStudent(
      studentSnapshot.id,
      studentSnapshot.data() ?? <String, dynamic>{},
    );
    final StudentAcademy academy = _mapAcademy(
      academySnapshot.id,
      academySnapshot.data() ?? <String, dynamic>{},
    );

    final String? blockedReason = _blockedReason(academy, student);
    if (blockedReason != null) {
      return StudentWorkspace(
        context: context,
        student: student,
        academy: academy,
        groups: const <StudentGroup>[],
        lessons: const <StudentLesson>[],
        attendance: const <StudentAttendanceRecord>[],
        payments: const <StudentPayment>[],
        blocked: true,
        blockedMessage: blockedReason,
      );
    }

    final Set<String> groupIds = await _resolveGroupIds(context, student);
    final List<StudentGroup> groups = await _loadGroups(
      context.academyId,
      groupIds.toList(),
    );
    final List<Object> related = await Future.wait<Object>(<Future<Object>>[
      _loadLessons(context.academyId, groupIds.toList()),
      _loadAttendance(context.academyId, student.id),
      _loadPayments(context.academyId, student.id),
    ]);
    final List<StudentLesson> lessons = related[0] as List<StudentLesson>;
    final List<StudentAttendanceRecord> attendance =
        related[1] as List<StudentAttendanceRecord>;
    final List<StudentPayment> payments = related[2] as List<StudentPayment>;

    return StudentWorkspace(
      context: context,
      student: student,
      academy: academy,
      groups: groups,
      lessons: lessons,
      attendance: attendance,
      payments: payments,
      blocked: false,
      blockedMessage: '',
    );
  }

  Future<StudentContext> _resolveContext() async {
    final FirebaseAuth auth = _auth;
    final User? user = auth.currentUser;
    if (user == null) {
      throw const AuthException(message: StudentStrings.sessionExpired);
    }

    final DocumentSnapshot<Map<String, dynamic>> userSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();
    if (!userSnapshot.exists) {
      throw const AuthException(message: StudentStrings.notStudentAccount);
    }
    final Map<String, dynamic> data =
        userSnapshot.data() ?? <String, dynamic>{};
    final String role = _clean(data['role']).toLowerCase();
    final String academyId = _clean(data['academyId']);
    if ((role != 'student' && role != 'parent') || academyId.isEmpty) {
      throw const AuthException(message: StudentStrings.notStudentAccount);
    }

    String studentId = _clean(data['studentId']);
    if (studentId.isEmpty) {
      try {
        final QuerySnapshot<Map<String, dynamic>> byUid = await _students(
          academyId,
        ).where('uid', isEqualTo: user.uid).limit(1).get();
        if (byUid.docs.isNotEmpty) studentId = byUid.docs.first.id;
      } catch (_) {
        // Bounded lookup is best-effort; missing studentId surfaces below.
      }
      if (studentId.isNotEmpty) {
        try {
          await _firestore.collection('users').doc(user.uid).update(
            <String, dynamic>{'studentId': studentId},
          );
        } catch (_) {
          // Linking is best-effort; the loaded workspace still works.
        }
      }
    }
    if (studentId.isEmpty) {
      throw const AuthException(message: StudentStrings.studentLinkMissing);
    }

    return StudentContext(
      uid: user.uid,
      academyId: academyId,
      studentId: studentId,
    );
  }

  String? _blockedReason(StudentAcademy academy, StudentInfo student) {
    if (student.status == 'inactive') return StudentStrings.blockedStudent;
    final DateTime now = DateTime.now();
    final bool expired =
        academy.subscriptionStatus == 'expired' ||
        academy.subscriptionStatus == 'cancelled' ||
        (academy.end != null && academy.end!.isBefore(now));
    if (academy.manualSuspension || academy.status == 'suspended' || expired) {
      return StudentStrings.blockedSubscription;
    }
    return null;
  }

  Future<Set<String>> _resolveGroupIds(
    StudentContext context,
    StudentInfo student,
  ) async {
    final Set<String> ids = <String>{
      for (final String id in student.groupIds)
        if (id.trim().isNotEmpty) id.trim(),
    };
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _members(
        context.academyId,
      ).where('studentId', isEqualTo: student.id).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        if (_clean(data['status']).toLowerCase() == 'inactive') continue;
        final String groupId = _clean(data['groupId']);
        if (groupId.isNotEmpty) ids.add(groupId);
      }
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      // Fall back to the groupIds stored on the student profile.
    }
    return ids;
  }

  Future<List<StudentGroup>> _loadGroups(
    String academyId,
    List<String> groupIds,
  ) async {
    if (groupIds.isEmpty) return const <StudentGroup>[];
    final List<StudentGroup> rows = <StudentGroup>[];
    for (final List<String> chunk in _chunks(groupIds)) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _groups(
        academyId,
      ).where(FieldPath.documentId, whereIn: chunk).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        rows.add(_mapGroup(doc.id, doc.data()));
      }
    }
    rows.sort((StudentGroup a, StudentGroup b) => a.name.compareTo(b.name));
    return rows;
  }

  Future<List<StudentLesson>> _loadLessons(
    String academyId,
    List<String> groupIds,
  ) async {
    if (groupIds.isEmpty) return const <StudentLesson>[];
    final List<StudentLesson> rows = <StudentLesson>[];
    for (final List<String> chunk in _chunks(groupIds)) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _lessons(
        academyId,
      ).where('groupId', whereIn: chunk).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        rows.add(_mapLesson(doc.id, doc.data()));
      }
    }
    rows.sort((StudentLesson a, StudentLesson b) {
      final int byDate = a.dateString.compareTo(b.dateString);
      if (byDate != 0) return byDate;
      return a.startTime.compareTo(b.startTime);
    });
    return rows;
  }

  Future<List<StudentAttendanceRecord>> _loadAttendance(
    String academyId,
    String studentId,
  ) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _attendance(
      academyId,
    ).where('studentId', isEqualTo: studentId).get();
    final List<StudentAttendanceRecord> rows =
        snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                  _mapAttendance(doc.id, doc.data()),
            )
            .toList()
          ..sort((StudentAttendanceRecord a, StudentAttendanceRecord b) {
            final int byDate = b.date.compareTo(a.date);
            if (byDate != 0) return byDate;
            return b.id.compareTo(a.id);
          });
    return rows;
  }

  Future<List<StudentPayment>> _loadPayments(
    String academyId,
    String studentId,
  ) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _payments(
      academyId,
    ).where('studentId', isEqualTo: studentId).get();
    final List<StudentPayment> rows =
        snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                  _mapPayment(doc.id, doc.data()),
            )
            .toList()
          ..sort((StudentPayment a, StudentPayment b) {
            final int byDate = b.date.compareTo(a.date);
            if (byDate != 0) return byDate;
            final int aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
            final int bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
            return bTime.compareTo(aTime);
          });
    return rows;
  }

  // ---------------------------------------------------------------------------
  // Mapping
  // ---------------------------------------------------------------------------

  StudentInfo _mapStudent(String id, Map<String, dynamic> data) {
    final String fullName = _clean(data['fullName']);
    final String studentNumber = _clean(data['studentNumber']);
    final String studentCode = _clean(data['studentCode']);
    final String parentPhone = _clean(data['parentPhone']);
    final String guardianPhone = _clean(data['guardianPhone']);
    final String authEmail = _clean(data['authEmail']);
    return StudentInfo(
      id: id,
      uid: _clean(data['uid']),
      name: fullName.isNotEmpty ? fullName : _clean(data['name']),
      studentNumber: studentNumber.isNotEmpty
          ? studentNumber
          : (studentCode.isNotEmpty ? studentCode : id),
      studentCode: studentCode.isNotEmpty ? studentCode : studentNumber,
      authEmail: authEmail.isNotEmpty ? authEmail : _clean(data['email']),
      phone: _clean(data['phone']),
      guardian: _clean(data['guardianName']).isNotEmpty
          ? _clean(data['guardianName'])
          : _clean(data['guardian']),
      guardianPhone: parentPhone.isNotEmpty ? parentPhone : guardianPhone,
      parentPhone: parentPhone.isNotEmpty ? parentPhone : guardianPhone,
      address: _clean(data['address']),
      birthDate: _clean(data['birthDate']),
      age: data['age'] == null || data['age'] == ''
          ? null
          : _asInt(data['age']),
      gender: _clean(data['gender']),
      countryName: _clean(data['countryName']),
      status: _recordStatus(data['status']),
      balance: _asDouble(data['balance']),
      groupIds: _stringList(data['groupIds']),
    );
  }

  StudentAcademy _mapAcademy(String id, Map<String, dynamic> data) {
    return StudentAcademy(
      id: id,
      name: _clean(data['name']),
      logoUrl: _clean(data['logoUrl']),
      phone: _clean(data['phone']),
      address: _clean(data['address']),
      status: _clean(data['status']).isNotEmpty
          ? _clean(data['status'])
          : 'active',
      subscriptionStatus: _clean(data['subscriptionStatus']).isNotEmpty
          ? _clean(data['subscriptionStatus'])
          : 'active',
      manualSuspension: _asBool(data['manualSuspension']),
      end:
          _asDate(data['subscriptionEnd']) ??
          _asDate(data['end']) ??
          _asDate(data['subscriptionEndsAt']),
    );
  }

  StudentGroup _mapGroup(String id, Map<String, dynamic> data) {
    return StudentGroup(
      id: id,
      name: _clean(data['name']),
      subject: _clean(data['subject']),
      location: _clean(data['location']).isNotEmpty
          ? _clean(data['location'])
          : (_clean(data['room']).isNotEmpty
                ? _clean(data['room'])
                : _clean(data['hall'])),
      workingDays: _mapWorkingDays(data['workingDays']),
      capacity: _asInt(data['capacity']),
      fee: _asDouble(data['fee']),
      legacySchedule: _clean(data['schedule']),
    );
  }

  List<StudentWorkingDay> _mapWorkingDays(Object? raw) {
    const List<String> canonical = <String>[
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    const int defaultStart = 9 * 60;
    const int defaultEnd = 22 * 60;
    const Set<String> defaultAvailable = <String>{
      'monday',
      'tuesday',
      'wednesday',
    };

    final Map<String, StudentWorkingDay> parsed = <String, StudentWorkingDay>{};
    if (raw is List) {
      for (final Object? item in raw) {
        if (item is! Map) continue;
        final Map<Object?, Object?> record = item;
        final String day = _clean(record['day']).toLowerCase();
        if (day.isEmpty) continue;
        parsed[day] = StudentWorkingDay(
          day: day,
          isAvailable: record['isAvailable'] == true,
          startTime: _asInt(record['startTime'], defaultStart),
          endTime: _asInt(record['endTime'], defaultEnd),
        );
      }
    }
    final bool hasStoredSchedule = parsed.isNotEmpty;
    return canonical.map((String day) {
      final StudentWorkingDay? existing = parsed[day];
      if (existing != null) return existing;
      return StudentWorkingDay(
        day: day,
        isAvailable: !hasStoredSchedule && defaultAvailable.contains(day),
        startTime: defaultStart,
        endTime: defaultEnd,
      );
    }).toList();
  }

  StudentLesson _mapLesson(String id, Map<String, dynamic> data) {
    String dateString = _clean(data['dateString']);
    if (dateString.isEmpty) {
      final Object? rawDate = data['date'] ?? data['dateTimestamp'];
      if (rawDate is String) {
        dateString = rawDate.trim();
      } else {
        final DateTime? parsed = _asDate(rawDate);
        if (parsed != null) dateString = StudentFormatters.dateString(parsed);
      }
    }
    String dayOfWeek = _clean(data['dayOfWeek']).toLowerCase();
    if (dayOfWeek.isEmpty) {
      final DateTime? parsed = StudentFormatters.parseDateString(dateString);
      if (parsed != null) {
        dayOfWeek = StudentFormatters.dayKeyOf(parsed);
      }
    }
    return StudentLesson(
      id: id,
      groupId: _clean(data['groupId']),
      groupName: _clean(data['groupName']).isNotEmpty
          ? _clean(data['groupName'])
          : _clean(data['group']),
      subject: _clean(data['subject']).isNotEmpty
          ? _clean(data['subject'])
          : _clean(data['title']),
      teacherName: _clean(data['teacherName']),
      dateString: dateString,
      dayOfWeek: dayOfWeek,
      startTime: _asInt(data['startTime']),
      endTime: _asInt(data['endTime']),
      location: _clean(data['location']),
      status: StudentLessonStatus.fromValue(data['status']),
      isAttendanceRecorded: _asBool(data['isAttendanceRecorded']),
      presentCount: _asInt(data['presentCount']),
      absentCount: _asInt(data['absentCount']),
      lateCount: _asInt(data['lateCount']),
      notes: _clean(data['notes']),
    );
  }

  StudentAttendanceRecord _mapAttendance(String id, Map<String, dynamic> data) {
    return StudentAttendanceRecord(
      id: id,
      lessonId: _clean(data['lessonId']),
      groupId: _clean(data['groupId']),
      groupName: _clean(data['groupName']),
      studentId: _clean(data['studentId']),
      studentName: _clean(data['studentName']),
      status: StudentAttendanceStatus.fromValue(data['status']),
      date: _clean(data['date']),
      notes: _clean(data['notes']),
    );
  }

  StudentPayment _mapPayment(String id, Map<String, dynamic> data) {
    final String month = _clean(data['month']);
    return StudentPayment(
      id: id,
      studentId: _clean(data['studentId']),
      studentName: _clean(data['student']).isNotEmpty
          ? _clean(data['student'])
          : _clean(data['studentName']),
      groupId: _clean(data['groupId']),
      groupName: _clean(data['groupName']),
      month: month,
      monthKey: StudentFormatters.normalizeBillingMonth(month),
      requiredAmount: _asDouble(data['requiredAmount']),
      paidAmount: _asDouble(data['paidAmount']),
      method: _clean(data['method']),
      date: _clean(data['date']),
      notes: _clean(data['notes']),
      createdAt: _asDate(data['createdAt']),
    );
  }

  // ---------------------------------------------------------------------------
  // Small parsing helpers
  // ---------------------------------------------------------------------------

  static String _clean(Object? value) {
    if (value == null) return '';
    return value is String ? value.trim() : value.toString().trim();
  }

  static int _asInt(Object? value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.truncate();
    if (value is String) {
      final num? parsed = num.tryParse(value.trim());
      if (parsed != null) return parsed.truncate();
    }
    return fallback;
  }

  static double _asDouble(Object? value, [double fallback = 0]) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final double? parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
    return fallback;
  }

  static bool _asBool(Object? value) => value == true;

  static DateTime? _asDate(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true).toLocal();
    }
    if (value is String) {
      final String trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return DateTime.tryParse(trimmed) ??
          StudentFormatters.parseDateString(trimmed);
    }
    return null;
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const <String>[];
    return value
        .map(_clean)
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static String _recordStatus(Object? value) {
    final String raw = _clean(value).toLowerCase();
    if (raw == 'inactive' || raw == 'غير نشط') return 'inactive';
    if (raw == 'pending') return 'pending';
    return 'active';
  }

  static List<List<T>> _chunks<T>(List<T> items) {
    final List<List<T>> result = <List<T>>[];
    for (int index = 0; index < items.length; index += _chunkSize) {
      final int end = index + _chunkSize;
      result.add(items.sublist(index, end > items.length ? items.length : end));
    }
    return result;
  }
}
