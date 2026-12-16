import 'package:equatable/equatable.dart';

import '../../../../core/constants/teacher_strings.dart';

/// Status of a scheduled lesson.
enum TeacherLessonStatus {
  scheduled('scheduled'),
  inProgress('inProgress'),
  completed('completed'),
  cancelled('cancelled'),
  holiday('holiday');

  const TeacherLessonStatus(this.value);

  final String value;

  static TeacherLessonStatus fromValue(Object? raw) {
    final String value = (raw ?? '').toString().trim().toLowerCase();
    if (value == 'inprogress' ||
        value == 'in_progress' ||
        value == 'in progress') {
      return TeacherLessonStatus.inProgress;
    }
    if (value == 'completed') return TeacherLessonStatus.completed;
    if (value == 'cancelled' || value == 'canceled') {
      return TeacherLessonStatus.cancelled;
    }
    if (value == 'holiday') return TeacherLessonStatus.holiday;
    return TeacherLessonStatus.scheduled;
  }

  String get labelAr => switch (this) {
    TeacherLessonStatus.scheduled => TeacherStrings.lessonScheduled,
    TeacherLessonStatus.inProgress => TeacherStrings.lessonInProgress,
    TeacherLessonStatus.completed => TeacherStrings.lessonCompleted,
    TeacherLessonStatus.cancelled => TeacherStrings.lessonCancelled,
    TeacherLessonStatus.holiday => TeacherStrings.lessonHoliday,
  };

  /// Matches the Firestore rules: teachers may record attendance or notes
  /// only while a lesson is still scheduled or in progress.
  bool get isEditable =>
      this == TeacherLessonStatus.scheduled ||
      this == TeacherLessonStatus.inProgress;
}

/// Attendance state for one student in one lesson.
enum TeacherAttendanceStatus {
  present('present'),
  absent('absent'),
  late('late'),
  notRecorded('notRecorded');

  const TeacherAttendanceStatus(this.value);

  final String value;

  static TeacherAttendanceStatus fromValue(Object? raw) {
    return switch ((raw ?? '').toString().trim().toLowerCase()) {
      'present' => TeacherAttendanceStatus.present,
      'absent' => TeacherAttendanceStatus.absent,
      'late' => TeacherAttendanceStatus.late,
      _ => TeacherAttendanceStatus.notRecorded,
    };
  }

  String get labelAr => switch (this) {
    TeacherAttendanceStatus.present => TeacherStrings.statusPresent,
    TeacherAttendanceStatus.absent => TeacherStrings.statusAbsent,
    TeacherAttendanceStatus.late => TeacherStrings.statusLate,
    TeacherAttendanceStatus.notRecorded => TeacherStrings.statusNotRecorded,
  };
}

class TeacherContext extends Equatable {
  const TeacherContext({
    required this.uid,
    required this.academyId,
    required this.teacherId,
  });

  final String uid;
  final String academyId;
  final String teacherId;

  @override
  List<Object?> get props => <Object?>[uid, academyId, teacherId];
}

class TeacherInfo extends Equatable {
  const TeacherInfo({
    required this.id,
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.specialty,
    required this.address,
    required this.status,
    required this.photoUrl,
    required this.photoPath,
    this.updatedAt,
  });

  final String id;
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String specialty;
  final String address;
  final String status;
  final String photoUrl;
  final String photoPath;
  final DateTime? updatedAt;

  bool get isActive => status != 'inactive';

  String get displayName =>
      name.trim().isEmpty ? TeacherStrings.teacherFallback : name.trim();

  TeacherInfo copyWith({
    String? name,
    String? email,
    String? phone,
    String? specialty,
    String? address,
    String? status,
    String? photoUrl,
    String? photoPath,
  }) {
    return TeacherInfo(
      id: id,
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      specialty: specialty ?? this.specialty,
      address: address ?? this.address,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPath: photoPath ?? this.photoPath,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    uid,
    name,
    email,
    phone,
    specialty,
    address,
    status,
    photoUrl,
    photoPath,
    updatedAt,
  ];
}

class TeacherAcademy extends Equatable {
  const TeacherAcademy({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.status,
    required this.subscriptionStatus,
    required this.manualSuspension,
    this.end,
  });

  final String id;
  final String name;
  final String logoUrl;
  final String status;
  final String subscriptionStatus;
  final bool manualSuspension;
  final DateTime? end;

  String get displayName => name.trim().isEmpty ? 'السنتر' : name.trim();

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    logoUrl,
    status,
    subscriptionStatus,
    manualSuspension,
    end,
  ];
}

class TeacherWorkingDay extends Equatable {
  const TeacherWorkingDay({
    required this.day,
    required this.isAvailable,
    required this.startTime,
    required this.endTime,
  });

  final String day;
  final bool isAvailable;
  final int startTime;
  final int endTime;

  @override
  List<Object?> get props => <Object?>[day, isAvailable, startTime, endTime];
}

class TeacherGroup extends Equatable {
  const TeacherGroup({
    required this.id,
    required this.name,
    required this.subject,
    required this.location,
    required this.workingDays,
    required this.capacity,
    required this.fee,
    required this.teacherIds,
    required this.legacySchedule,
  });

  final String id;
  final String name;
  final String subject;
  final String location;
  final List<TeacherWorkingDay> workingDays;
  final int capacity;
  final double fee;
  final List<String> teacherIds;
  final String legacySchedule;

  TeacherGroup copyWith({List<TeacherWorkingDay>? workingDays}) {
    return TeacherGroup(
      id: id,
      name: name,
      subject: subject,
      location: location,
      workingDays: workingDays ?? this.workingDays,
      capacity: capacity,
      fee: fee,
      teacherIds: teacherIds,
      legacySchedule: legacySchedule,
    );
  }

  /// Cancelled working days are ignored in the UI; default days are handled
  /// while mapping from Firestore.
  List<TeacherWorkingDay> get activeWorkingDays {
    final List<TeacherWorkingDay> active =
        workingDays.where((TeacherWorkingDay day) => day.isAvailable).toList()
          ..sort((TeacherWorkingDay a, TeacherWorkingDay b) {
            final int byTime = a.startTime.compareTo(b.startTime);
            return byTime != 0 ? byTime : a.day.compareTo(b.day);
          });
    return active;
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    subject,
    location,
    workingDays,
    capacity,
    fee,
    teacherIds,
    legacySchedule,
  ];
}

class TeacherStudent extends Equatable {
  const TeacherStudent({
    required this.id,
    required this.name,
    required this.studentNumber,
    required this.phone,
    required this.guardian,
    required this.guardianPhone,
    required this.address,
    required this.notes,
    required this.groupIds,
    required this.status,
  });

  final String id;
  final String name;
  final String studentNumber;
  final String phone;
  final String guardian;
  final String guardianPhone;
  final String address;
  final String notes;
  final List<String> groupIds;
  final String status;

  String get statusLabelAr => switch (status) {
    'active' => TeacherStrings.studentStatusActive,
    'pending' => TeacherStrings.studentStatusPending,
    _ => TeacherStrings.studentStatusInactive,
  };

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    studentNumber,
    phone,
    guardian,
    guardianPhone,
    address,
    notes,
    groupIds,
    status,
  ];
}

class TeacherLesson extends Equatable {
  const TeacherLesson({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.subject,
    required this.dateString,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.status,
    required this.isAttendanceRecorded,
    required this.presentCount,
    required this.absentCount,
    required this.lateCount,
    required this.notes,
  });

  final String id;
  final String groupId;
  final String groupName;
  final String subject;
  final String dateString;
  final String dayOfWeek;
  final int startTime;
  final int endTime;
  final String location;
  final TeacherLessonStatus status;
  final bool isAttendanceRecorded;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final String notes;

  bool get isEditable => status.isEditable;

  int get markedCount => presentCount + absentCount + lateCount;

  double get attendanceRate =>
      markedCount == 0 ? 0 : (presentCount / markedCount) * 100;

  String get groupDisplayName =>
      groupName.trim().isEmpty ? 'مجموعة' : groupName.trim();

  TeacherLesson copyWith({
    String? notes,
    TeacherLessonStatus? status,
    bool? isAttendanceRecorded,
    int? presentCount,
    int? absentCount,
    int? lateCount,
  }) {
    return TeacherLesson(
      id: id,
      groupId: groupId,
      groupName: groupName,
      subject: subject,
      dateString: dateString,
      dayOfWeek: dayOfWeek,
      startTime: startTime,
      endTime: endTime,
      location: location,
      status: status ?? this.status,
      isAttendanceRecorded: isAttendanceRecorded ?? this.isAttendanceRecorded,
      presentCount: presentCount ?? this.presentCount,
      absentCount: absentCount ?? this.absentCount,
      lateCount: lateCount ?? this.lateCount,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    groupId,
    groupName,
    subject,
    dateString,
    dayOfWeek,
    startTime,
    endTime,
    location,
    status,
    isAttendanceRecorded,
    presentCount,
    absentCount,
    lateCount,
    notes,
  ];
}

class TeacherAttendanceRecord extends Equatable {
  const TeacherAttendanceRecord({
    required this.id,
    required this.lessonId,
    required this.groupId,
    required this.groupName,
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.date,
    required this.notes,
  });

  final String id;
  final String lessonId;
  final String groupId;
  final String groupName;
  final String studentId;
  final String studentName;
  final TeacherAttendanceStatus status;
  final String date;
  final String notes;

  @override
  List<Object?> get props => <Object?>[
    id,
    lessonId,
    groupId,
    groupName,
    studentId,
    studentName,
    status,
    date,
    notes,
  ];
}

class TeacherLessonRoster extends Equatable {
  const TeacherLessonRoster({required this.students, required this.records});

  final List<TeacherStudent> students;
  final List<TeacherAttendanceRecord> records;

  @override
  List<Object?> get props => <Object?>[students, records];
}

class TeacherAttendanceDraftRow extends Equatable {
  const TeacherAttendanceDraftRow({
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.notes,
  });

  final String studentId;
  final String studentName;
  final TeacherAttendanceStatus status;
  final String notes;

  @override
  List<Object?> get props => <Object?>[studentId, studentName, status, notes];
}

class UpdatedTeacherProfile extends Equatable {
  const UpdatedTeacherProfile({
    required this.name,
    required this.phone,
    required this.address,
    required this.specialty,
    required this.photoUrl,
    required this.photoPath,
  });

  final String name;
  final String phone;
  final String address;
  final String specialty;
  final String photoUrl;
  final String photoPath;

  @override
  List<Object?> get props => <Object?>[
    name,
    phone,
    address,
    specialty,
    photoUrl,
    photoPath,
  ];
}

class TeacherNotification extends Equatable {
  const TeacherNotification({
    required this.id,
    required this.academyId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.senderName,
    this.createdAt,
  });

  final String id;
  final String academyId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String senderName;
  final DateTime? createdAt;

  TeacherNotification copyWith({bool? isRead}) {
    return TeacherNotification(
      id: id,
      academyId: academyId,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      senderName: senderName,
      createdAt: createdAt,
    );
  }

  String get typeLabelAr => switch (type) {
    'system' => TeacherStrings.notificationTypeSystem,
    'teacher' => TeacherStrings.notificationTypeTeacher,
    _ => TeacherStrings.notificationTypeGeneral,
  };

  @override
  List<Object?> get props => <Object?>[
    id,
    academyId,
    title,
    message,
    type,
    isRead,
    senderName,
    createdAt,
  ];
}

/// Aggregated teacher workspace loaded once and shared by all teacher tabs.
class TeacherWorkspace extends Equatable {
  const TeacherWorkspace({
    required this.context,
    required this.teacher,
    required this.academy,
    required this.groups,
    required this.students,
    required this.lessons,
    required this.blocked,
    required this.blockedMessage,
  });

  final TeacherContext context;
  final TeacherInfo teacher;
  final TeacherAcademy academy;
  final List<TeacherGroup> groups;
  final List<TeacherStudent> students;
  final List<TeacherLesson> lessons;
  final bool blocked;
  final String blockedMessage;

  int studentsInGroup(String groupId) => students
      .where((TeacherStudent student) => student.groupIds.contains(groupId))
      .length;

  String groupNameOf(String groupId) {
    for (final TeacherGroup group in groups) {
      if (group.id == groupId) return group.name;
    }
    return '';
  }

  String groupNamesOf(TeacherStudent student) => student.groupIds
      .map(groupNameOf)
      .where((String name) => name.isNotEmpty)
      .join('، ');

  List<TeacherLesson> lessonsForDate(String date) {
    final List<TeacherLesson> rows =
        lessons
            .where((TeacherLesson lesson) => lesson.dateString == date)
            .toList()
          ..sort(
            (TeacherLesson a, TeacherLesson b) =>
                a.startTime.compareTo(b.startTime),
          );
    return rows;
  }

  /// Lessons the teacher can still record (scheduled or in progress) without
  /// attendance yet.
  List<TeacherLesson> get pendingAttendanceLessons => lessons
      .where(
        (TeacherLesson lesson) =>
            lesson.isEditable && !lesson.isAttendanceRecorded,
      )
      .toList();

  List<TeacherLesson> upcomingLessons({DateTime? now}) {
    final DateTime current = now ?? DateTime.now();
    final String today = teacherDateString(current);
    final int minutes = current.hour * 60 + current.minute;
    final List<TeacherLesson> rows =
        lessons
            .where(
              (TeacherLesson lesson) =>
                  lesson.dateString.compareTo(today) > 0 ||
                  (lesson.dateString == today && lesson.startTime >= minutes),
            )
            .toList()
          ..sort((TeacherLesson a, TeacherLesson b) {
            final int byDate = a.dateString.compareTo(b.dateString);
            if (byDate != 0) return byDate;
            return a.startTime.compareTo(b.startTime);
          });
    return rows;
  }

  @override
  List<Object?> get props => <Object?>[
    context,
    teacher,
    academy,
    groups,
    students,
    lessons,
    blocked,
    blockedMessage,
  ];
}

/// Formats a [DateTime] as `yyyy-MM-dd` in local time.
String teacherDateString(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
