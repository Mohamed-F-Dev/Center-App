import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';

/// Status of a lesson as shown in the parent/student portal.
enum StudentLessonStatus {
  scheduled('scheduled'),
  inProgress('inProgress'),
  completed('completed'),
  cancelled('cancelled'),
  holiday('holiday');

  const StudentLessonStatus(this.value);

  final String value;

  static StudentLessonStatus fromValue(Object? raw) {
    final String value = (raw ?? '').toString().trim().toLowerCase();
    if (value == 'inprogress' ||
        value == 'in_progress' ||
        value == 'in progress') {
      return StudentLessonStatus.inProgress;
    }
    if (value == 'completed') return StudentLessonStatus.completed;
    if (value == 'cancelled' || value == 'canceled') {
      return StudentLessonStatus.cancelled;
    }
    if (value == 'holiday') return StudentLessonStatus.holiday;
    return StudentLessonStatus.scheduled;
  }

  String get labelAr => switch (this) {
    StudentLessonStatus.scheduled => StudentStrings.lessonScheduled,
    StudentLessonStatus.inProgress => StudentStrings.lessonInProgress,
    StudentLessonStatus.completed => StudentStrings.lessonCompleted,
    StudentLessonStatus.cancelled => StudentStrings.lessonCancelled,
    StudentLessonStatus.holiday => StudentStrings.lessonHoliday,
  };

  bool get isUpcomingCandidate =>
      this == StudentLessonStatus.scheduled ||
      this == StudentLessonStatus.inProgress;
}

enum StudentAttendanceStatus {
  present('present'),
  absent('absent'),
  late('late'),
  notRecorded('notRecorded');

  const StudentAttendanceStatus(this.value);

  final String value;

  static StudentAttendanceStatus fromValue(Object? raw) {
    return switch ((raw ?? '').toString().trim().toLowerCase()) {
      'present' => StudentAttendanceStatus.present,
      'absent' => StudentAttendanceStatus.absent,
      'late' => StudentAttendanceStatus.late,
      _ => StudentAttendanceStatus.notRecorded,
    };
  }

  String get labelAr => switch (this) {
    StudentAttendanceStatus.present => StudentStrings.statusPresent,
    StudentAttendanceStatus.absent => StudentStrings.statusAbsent,
    StudentAttendanceStatus.late => StudentStrings.statusLate,
    StudentAttendanceStatus.notRecorded => StudentStrings.statusNotRecorded,
  };
}

enum StudentPaymentStatus {
  paid,
  partial,
  unpaid;

  String get labelAr => switch (this) {
    StudentPaymentStatus.paid => StudentStrings.paymentPaid,
    StudentPaymentStatus.partial => StudentStrings.paymentPartial,
    StudentPaymentStatus.unpaid => StudentStrings.paymentUnpaid,
  };

  static StudentPaymentStatus fromAmounts({
    required double requiredAmount,
    required double paidAmount,
  }) {
    if (requiredAmount > 0 && paidAmount >= requiredAmount) {
      return StudentPaymentStatus.paid;
    }
    if (paidAmount > 0) return StudentPaymentStatus.partial;
    return StudentPaymentStatus.unpaid;
  }
}

class StudentContext extends Equatable {
  const StudentContext({
    required this.uid,
    required this.academyId,
    required this.studentId,
  });

  final String uid;
  final String academyId;
  final String studentId;

  @override
  List<Object?> get props => <Object?>[uid, academyId, studentId];
}

class StudentInfo extends Equatable {
  const StudentInfo({
    required this.id,
    required this.uid,
    required this.name,
    required this.studentNumber,
    required this.studentCode,
    required this.authEmail,
    required this.phone,
    required this.guardian,
    required this.guardianPhone,
    required this.parentPhone,
    required this.address,
    required this.birthDate,
    required this.gender,
    required this.countryName,
    required this.status,
    required this.balance,
    required this.groupIds,
    this.age,
  });

  final String id;
  final String uid;
  final String name;
  final String studentNumber;
  final String studentCode;
  final String authEmail;
  final String phone;
  final String guardian;
  final String guardianPhone;
  final String parentPhone;
  final String address;
  final String birthDate;
  final int? age;
  final String gender;
  final String countryName;
  final String status;
  final double balance;
  final List<String> groupIds;

  String get displayName =>
      name.trim().isEmpty ? StudentStrings.studentFallback : name.trim();

  String get displayCode {
    if (studentCode.trim().isNotEmpty) return studentCode.trim();
    if (studentNumber.trim().isNotEmpty) return studentNumber.trim();
    return id;
  }

  String get effectiveGuardianPhone =>
      parentPhone.trim().isNotEmpty ? parentPhone.trim() : guardianPhone.trim();

  bool get isActive => status == 'active';

  String get statusLabelAr => switch (status) {
    'active' => StudentStrings.studentActive,
    'pending' => StudentStrings.studentPending,
    _ => StudentStrings.studentInactive,
  };

  @override
  List<Object?> get props => <Object?>[
    id,
    uid,
    name,
    studentNumber,
    studentCode,
    authEmail,
    phone,
    guardian,
    guardianPhone,
    parentPhone,
    address,
    birthDate,
    age,
    gender,
    countryName,
    status,
    balance,
    groupIds,
  ];
}

class StudentAcademy extends Equatable {
  const StudentAcademy({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.phone,
    required this.address,
    required this.status,
    required this.subscriptionStatus,
    required this.manualSuspension,
    this.end,
  });

  final String id;
  final String name;
  final String logoUrl;
  final String phone;
  final String address;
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
    phone,
    address,
    status,
    subscriptionStatus,
    manualSuspension,
    end,
  ];
}

class StudentWorkingDay extends Equatable {
  const StudentWorkingDay({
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

class StudentGroup extends Equatable {
  const StudentGroup({
    required this.id,
    required this.name,
    required this.subject,
    required this.location,
    required this.workingDays,
    required this.capacity,
    required this.fee,
    required this.legacySchedule,
  });

  final String id;
  final String name;
  final String subject;
  final String location;
  final List<StudentWorkingDay> workingDays;
  final int capacity;
  final double fee;
  final String legacySchedule;

  String get displayName => name.trim().isEmpty ? 'مجموعة' : name.trim();

  List<StudentWorkingDay> get activeWorkingDays {
    final List<StudentWorkingDay> active =
        workingDays.where((StudentWorkingDay day) => day.isAvailable).toList()
          ..sort((StudentWorkingDay a, StudentWorkingDay b) {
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
    legacySchedule,
  ];
}

class StudentLesson extends Equatable {
  const StudentLesson({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.subject,
    required this.teacherName,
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
  final String teacherName;
  final String dateString;
  final String dayOfWeek;
  final int startTime;
  final int endTime;
  final String location;
  final StudentLessonStatus status;
  final bool isAttendanceRecorded;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final String notes;

  String get groupDisplayName =>
      groupName.trim().isEmpty ? 'مجموعة' : groupName.trim();

  @override
  List<Object?> get props => <Object?>[
    id,
    groupId,
    groupName,
    subject,
    teacherName,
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

class StudentAttendanceRecord extends Equatable {
  const StudentAttendanceRecord({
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
  final StudentAttendanceStatus status;
  final String date;
  final String notes;

  bool get hasNote => notes.trim().isNotEmpty;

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

class StudentPayment extends Equatable {
  const StudentPayment({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.groupId,
    required this.groupName,
    required this.month,
    required this.monthKey,
    required this.requiredAmount,
    required this.paidAmount,
    required this.method,
    required this.date,
    required this.notes,
    this.createdAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String groupId;
  final String groupName;
  final String month;
  final String monthKey;
  final double requiredAmount;
  final double paidAmount;
  final String method;
  final String date;
  final String notes;
  final DateTime? createdAt;

  double get remainingAmount => math.max(0, requiredAmount - paidAmount);

  StudentPaymentStatus get status => StudentPaymentStatus.fromAmounts(
    requiredAmount: requiredAmount,
    paidAmount: paidAmount,
  );

  /// Older payment documents without a group id count toward any group of the
  /// same month, mirroring the admin web app.
  bool appliesToGroup(String groupId) {
    final String own = this.groupId.trim();
    return own.isEmpty || own == groupId;
  }

  String get displayMonth => StudentFormatters.displayBillingMonth(month);

  @override
  List<Object?> get props => <Object?>[
    id,
    studentId,
    studentName,
    groupId,
    groupName,
    month,
    monthKey,
    requiredAmount,
    paidAmount,
    method,
    date,
    notes,
    createdAt,
  ];
}

class StudentAttendanceStats extends Equatable {
  const StudentAttendanceStats({
    required this.present,
    required this.absent,
    required this.late,
  });

  final int present;
  final int absent;
  final int late;

  int get totalRecorded => present + absent + late;

  int get rateRounded =>
      totalRecorded == 0 ? 0 : ((present / totalRecorded) * 100).round();

  @override
  List<Object?> get props => <Object?>[present, absent, late];
}

class StudentGroupDue extends Equatable {
  const StudentGroupDue({
    required this.group,
    required this.requiredAmount,
    required this.paidAmount,
  });

  final StudentGroup group;
  final double requiredAmount;
  final double paidAmount;

  double get remainingAmount => math.max(0, requiredAmount - paidAmount);

  StudentPaymentStatus get status => StudentPaymentStatus.fromAmounts(
    requiredAmount: requiredAmount,
    paidAmount: paidAmount,
  );

  double get progress {
    if (requiredAmount <= 0) return 0;
    return (paidAmount / requiredAmount).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => <Object?>[group, requiredAmount, paidAmount];
}

class StudentMonthDues extends Equatable {
  const StudentMonthDues({
    required this.monthKey,
    required this.requiredTotal,
    required this.paidTotal,
    required this.groups,
  });

  final String monthKey;
  final double requiredTotal;
  final double paidTotal;
  final List<StudentGroupDue> groups;

  bool get hasDues => requiredTotal > 0 || groups.isNotEmpty;

  double get remainingTotal => math.max(0, requiredTotal - paidTotal);

  double get progress {
    if (requiredTotal <= 0) return 0;
    return (paidTotal / requiredTotal).clamp(0, 1).toDouble();
  }

  StudentPaymentStatus get status => StudentPaymentStatus.fromAmounts(
    requiredAmount: requiredTotal,
    paidAmount: paidTotal,
  );

  @override
  List<Object?> get props => <Object?>[
    monthKey,
    requiredTotal,
    paidTotal,
    groups,
  ];
}

/// Aggregated student/parent workspace loaded once for all portal tabs.
class StudentWorkspace extends Equatable {
  const StudentWorkspace({
    required this.context,
    required this.student,
    required this.academy,
    required this.groups,
    required this.lessons,
    required this.attendance,
    required this.payments,
    required this.blocked,
    required this.blockedMessage,
  });

  final StudentContext context;
  final StudentInfo student;
  final StudentAcademy academy;
  final List<StudentGroup> groups;
  final List<StudentLesson> lessons;
  final List<StudentAttendanceRecord> attendance;
  final List<StudentPayment> payments;
  final bool blocked;
  final String blockedMessage;

  StudentGroup? groupById(String id) {
    for (final StudentGroup group in groups) {
      if (group.id == id) return group;
    }
    return null;
  }

  String groupNameOf(String groupId) => groupById(groupId)?.name ?? '';

  String groupNamesFor(StudentInfo info) => info.groupIds
      .map(groupNameOf)
      .where((String name) => name.isNotEmpty)
      .join('، ');

  StudentLesson? lessonById(String id) {
    for (final StudentLesson lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  List<StudentLesson> lessonsForDate(String date) {
    final List<StudentLesson> rows =
        lessons
            .where((StudentLesson lesson) => lesson.dateString == date)
            .toList()
          ..sort(
            (StudentLesson a, StudentLesson b) =>
                a.startTime.compareTo(b.startTime),
          );
    return rows;
  }

  /// Future lessons (including cancelled/holiday ones so parents can see
  /// schedule changes), sorted soonest first.
  List<StudentLesson> upcomingLessons({DateTime? now}) {
    final DateTime current = now ?? DateTime.now();
    final String today = StudentFormatters.todayString(current);
    final int minutes = current.hour * 60 + current.minute;
    final List<StudentLesson> rows =
        lessons
            .where(
              (StudentLesson lesson) =>
                  lesson.dateString.compareTo(today) > 0 ||
                  (lesson.dateString == today && lesson.startTime >= minutes),
            )
            .toList()
          ..sort((StudentLesson a, StudentLesson b) {
            final int byDate = a.dateString.compareTo(b.dateString);
            if (byDate != 0) return byDate;
            return a.startTime.compareTo(b.startTime);
          });
    return rows;
  }

  /// Nearest scheduled/in-progress upcoming lesson.
  StudentLesson? nextLesson({DateTime? now}) {
    for (final StudentLesson lesson in upcomingLessons(now: now)) {
      if (lesson.status.isUpcomingCandidate) return lesson;
    }
    return null;
  }

  /// Attendance records sorted newest first.
  List<StudentAttendanceRecord> get sortedAttendance {
    final List<StudentAttendanceRecord> rows =
        List<StudentAttendanceRecord>.of(attendance)
          ..sort((StudentAttendanceRecord a, StudentAttendanceRecord b) {
            final int byDate = b.date.compareTo(a.date);
            if (byDate != 0) return byDate;
            return b.id.compareTo(a.id);
          });
    return rows;
  }

  StudentAttendanceStats get attendanceStats {
    int present = 0;
    int absent = 0;
    int late = 0;
    for (final StudentAttendanceRecord record in attendance) {
      switch (record.status) {
        case StudentAttendanceStatus.present:
          present += 1;
        case StudentAttendanceStatus.absent:
          absent += 1;
        case StudentAttendanceStatus.late:
          late += 1;
        case StudentAttendanceStatus.notRecorded:
          break;
      }
    }
    return StudentAttendanceStats(present: present, absent: absent, late: late);
  }

  /// Attendance records that carry a teacher follow-up note, newest first.
  List<StudentAttendanceRecord> get teacherNotes {
    return sortedAttendance
        .where((StudentAttendanceRecord record) => record.hasNote)
        .toList();
  }

  StudentAttendanceStatus attendanceStatusForLesson(String lessonId) {
    for (final StudentAttendanceRecord record in attendance) {
      if (record.lessonId == lessonId) return record.status;
    }
    return StudentAttendanceStatus.notRecorded;
  }

  double get totalPaidAllTime => payments.fold<double>(
    0,
    (double sum, StudentPayment payment) => sum + payment.paidAmount,
  );

  /// Dues for a billing month (`YYYY-MM`): total required from group monthly
  /// fees, total paid from that month's payments, and per-group rows.
  StudentMonthDues monthDuesFor(String monthKey) {
    final List<StudentPayment> monthPayments = payments
        .where((StudentPayment payment) => payment.monthKey == monthKey)
        .toList();
    final double paidTotal = monthPayments.fold<double>(
      0,
      (double sum, StudentPayment payment) => sum + payment.paidAmount,
    );

    double requiredTotal = 0;
    final List<StudentGroupDue> rows = <StudentGroupDue>[];
    for (final StudentGroup group in groups) {
      final double required = group.fee > 0 ? group.fee : 0;
      if (required <= 0) continue;
      requiredTotal += required;
      double paid = 0;
      for (final StudentPayment payment in monthPayments) {
        if (payment.appliesToGroup(group.id)) paid += payment.paidAmount;
      }
      rows.add(
        StudentGroupDue(
          group: group,
          requiredAmount: required,
          paidAmount: paid,
        ),
      );
    }

    return StudentMonthDues(
      monthKey: monthKey,
      requiredTotal: requiredTotal,
      paidTotal: paidTotal,
      groups: rows,
    );
  }

  StudentMonthDues currentMonthDues({DateTime? now}) =>
      monthDuesFor(StudentFormatters.monthKeyFor(now ?? DateTime.now()));

  @override
  List<Object?> get props => <Object?>[
    context,
    student,
    academy,
    groups,
    lessons,
    attendance,
    payments,
    blocked,
    blockedMessage,
  ];
}
