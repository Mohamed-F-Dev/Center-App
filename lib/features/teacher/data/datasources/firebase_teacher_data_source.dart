import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../models/teacher_models.dart';

/// Firestore + Storage implementation of the teacher workspace.
///
/// Mirrors the web teacher workspace (`teacherWorkspace.ts`) so both clients
/// read and write the same documents and respect the same security rules.
class FirebaseTeacherDataSource {
  FirebaseTeacherDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _authOverride = firebaseAuth,
       _firestoreOverride = firestore,
       _storageOverride = storage;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;

  static const int _chunkSize = 30;
  static const int _maxPhotoBytes = 5 * 1024 * 1024;
  static const List<String> _photoExtensions = <String>[
    'png',
    'jpg',
    'jpeg',
    'webp',
  ];

  FirebaseAuth get _auth {
    try {
      return _authOverride ?? FirebaseAuth.instance;
    } catch (_) {
      throw const AuthException(message: TeacherStrings.sessionExpired);
    }
  }

  FirebaseFirestore get _firestore {
    try {
      return _firestoreOverride ?? FirebaseFirestore.instance;
    } catch (_) {
      throw const ServerException(message: TeacherStrings.genericError);
    }
  }

  FirebaseStorage get _storage {
    try {
      return _storageOverride ?? FirebaseStorage.instance;
    } catch (_) {
      throw const ServerException(message: TeacherStrings.genericError);
    }
  }

  CollectionReference<Map<String, dynamic>> _teachers(String academyId) =>
      _firestore.collection('academies').doc(academyId).collection('Teachers');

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

  CollectionReference<Map<String, dynamic>> _teacherNotifications(
    String academyId,
  ) => _firestore
      .collection('academies')
      .doc(academyId)
      .collection('teacherNotifications');

  // ---------------------------------------------------------------------------
  // Workspace
  // ---------------------------------------------------------------------------

  Future<TeacherWorkspace> loadWorkspace() async {
    final TeacherContext context = await _resolveContext();

    final List<DocumentSnapshot<Map<String, dynamic>>> core = await Future.wait(
      <Future<DocumentSnapshot<Map<String, dynamic>>>>[
        _teachers(context.academyId).doc(context.teacherId).get(),
        _firestore.collection('academies').doc(context.academyId).get(),
      ],
    );
    final DocumentSnapshot<Map<String, dynamic>> teacherSnapshot = core[0];
    final DocumentSnapshot<Map<String, dynamic>> academySnapshot = core[1];

    if (!teacherSnapshot.exists) {
      throw const ServerException(
        message: TeacherStrings.teacherProfileMissing,
      );
    }
    if (!academySnapshot.exists) {
      throw const ServerException(message: TeacherStrings.academyMissing);
    }

    final TeacherInfo teacher = _mapTeacher(
      teacherSnapshot.id,
      teacherSnapshot.data() ?? <String, dynamic>{},
    );
    final TeacherAcademy academy = _mapAcademy(
      academySnapshot.id,
      academySnapshot.data() ?? <String, dynamic>{},
    );

    final String? blockedReason = _blockedReason(academy, teacher);
    if (blockedReason != null) {
      return TeacherWorkspace(
        context: context,
        teacher: teacher,
        academy: academy,
        groups: const <TeacherGroup>[],
        students: const <TeacherStudent>[],
        lessons: const <TeacherLesson>[],
        blocked: true,
        blockedMessage: blockedReason,
      );
    }

    final QuerySnapshot<Map<String, dynamic>> groupSnapshot = await _groups(
      context.academyId,
    ).where('teacherIds', arrayContains: context.teacherId).get();
    final List<TeacherGroup> groups =
        groupSnapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                  _mapGroup(doc.id, doc.data()),
            )
            .toList()
          ..sort((TeacherGroup a, TeacherGroup b) => a.name.compareTo(b.name));

    final List<Object> secondary = await Future.wait<Object>(<Future<Object>>[
      _loadMemberships(context, groups.map((TeacherGroup g) => g.id).toList()),
      _loadLessons(context),
    ]);
    final Map<String, List<String>> memberships =
        secondary[0] as Map<String, List<String>>;
    final List<TeacherLesson> lessons = secondary[1] as List<TeacherLesson>;
    final List<TeacherStudent> students = await _loadStudents(
      context,
      memberships,
    );

    return TeacherWorkspace(
      context: context,
      teacher: teacher,
      academy: academy,
      groups: groups,
      students: students,
      lessons: lessons,
      blocked: false,
      blockedMessage: '',
    );
  }

  String? _blockedReason(TeacherAcademy academy, TeacherInfo teacher) {
    if (!teacher.isActive) return TeacherStrings.blockedTeacher;
    final DateTime now = DateTime.now();
    final bool expired =
        academy.subscriptionStatus == 'expired' ||
        academy.subscriptionStatus == 'cancelled' ||
        (academy.end != null && academy.end!.isBefore(now));
    if (academy.manualSuspension || academy.status == 'suspended' || expired) {
      return TeacherStrings.blockedSubscription;
    }
    return null;
  }

  Future<TeacherContext> _resolveContext() async {
    final FirebaseAuth auth = _auth;
    final User? user = auth.currentUser;
    if (user == null) {
      throw const AuthException(message: TeacherStrings.sessionExpired);
    }

    final DocumentSnapshot<Map<String, dynamic>> userSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();
    if (!userSnapshot.exists) {
      throw const AuthException(message: TeacherStrings.notTeacherAccount);
    }
    final Map<String, dynamic> data =
        userSnapshot.data() ?? <String, dynamic>{};
    final String role = _clean(data['role']);
    final String academyId = _clean(data['academyId']);
    if (role != 'teacher' || academyId.isEmpty) {
      throw const AuthException(message: TeacherStrings.notTeacherAccount);
    }

    String teacherId = _clean(data['teacherId']);
    if (teacherId.isEmpty) {
      final String email = (user.email ?? '').trim().toLowerCase();
      if (email.isNotEmpty) {
        final QuerySnapshot<Map<String, dynamic>> byEmail = await _teachers(
          academyId,
        ).where('email', isEqualTo: email).limit(1).get();
        if (byEmail.docs.isNotEmpty) teacherId = byEmail.docs.first.id;
      }
      if (teacherId.isEmpty) {
        final QuerySnapshot<Map<String, dynamic>> byUid = await _teachers(
          academyId,
        ).where('uid', isEqualTo: user.uid).limit(1).get();
        if (byUid.docs.isNotEmpty) teacherId = byUid.docs.first.id;
      }
      if (teacherId.isNotEmpty) {
        try {
          await _firestore.collection('users').doc(user.uid).update(
            <String, dynamic>{'teacherId': teacherId},
          );
        } catch (_) {
          // Legacy teacher docs might be rejected by rules; bounded queries
          // below still surface a clear Arabic permission error if needed.
        }
      }
    }
    if (teacherId.isEmpty) {
      throw const AuthException(message: TeacherStrings.teacherLinkMissing);
    }

    return TeacherContext(
      uid: user.uid,
      academyId: academyId,
      teacherId: teacherId,
    );
  }

  Future<Map<String, List<String>>> _loadMemberships(
    TeacherContext context,
    List<String> groupIds,
  ) async {
    final Map<String, List<String>> groupIdsByStudent =
        <String, List<String>>{};
    if (groupIds.isEmpty) return groupIdsByStudent;

    for (final List<String> chunk in _chunks(groupIds)) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _members(
        context.academyId,
      ).where('groupId', whereIn: chunk).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        if (_clean(data['status']).toLowerCase() != 'active') continue;
        final String studentId = _clean(data['studentId']);
        final String groupId = _clean(data['groupId']);
        if (studentId.isEmpty || groupId.isEmpty) continue;
        final List<String> current = groupIdsByStudent[studentId] ?? <String>[];
        if (!current.contains(groupId)) current.add(groupId);
        groupIdsByStudent[studentId] = current;
      }
    }
    return groupIdsByStudent;
  }

  Future<List<TeacherLesson>> _loadLessons(TeacherContext context) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _lessons(
      context.academyId,
    ).where('teacherIds', arrayContains: context.teacherId).get();
    final List<TeacherLesson> lessons =
        snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                  _mapLesson(doc.id, doc.data()),
            )
            .toList()
          ..sort((TeacherLesson a, TeacherLesson b) {
            final int byDate = a.dateString.compareTo(b.dateString);
            if (byDate != 0) return byDate;
            return a.startTime.compareTo(b.startTime);
          });
    return lessons;
  }

  Future<List<TeacherStudent>> _loadStudents(
    TeacherContext context,
    Map<String, List<String>> groupIdsByStudent,
  ) async {
    if (groupIdsByStudent.isEmpty) return const <TeacherStudent>[];
    final Map<String, TeacherStudent> students = <String, TeacherStudent>{};

    for (final List<String> chunk in _chunks(groupIdsByStudent.keys.toList())) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _students(
        context.academyId,
      ).where(FieldPath.documentId, whereIn: chunk).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        students[doc.id] = _mapStudent(
          doc.id,
          doc.data(),
          groupIdsByStudent[doc.id] ?? <String>[],
        );
      }
    }

    final List<TeacherStudent> rows = students.values.toList()
      ..sort((TeacherStudent a, TeacherStudent b) => a.name.compareTo(b.name));
    return rows;
  }

  // ---------------------------------------------------------------------------
  // Attendance / student follow-up
  // ---------------------------------------------------------------------------

  Future<TeacherLessonRoster> loadLessonRoster(
    TeacherContext context,
    TeacherLesson lesson,
  ) async {
    final List<QuerySnapshot<Map<String, dynamic>>> snapshots =
        await Future.wait<QuerySnapshot<Map<String, dynamic>>>(
          <Future<QuerySnapshot<Map<String, dynamic>>>>[
            _attendance(context.academyId)
                .where('lessonId', isEqualTo: lesson.id)
                .get(),
            _members(context.academyId)
                .where('groupId', isEqualTo: lesson.groupId)
                .get(),
          ],
        );

    final List<TeacherAttendanceRecord> records =
        snapshots[0].docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                  _mapAttendance(doc.id, doc.data()),
            )
            .toList()
          ..sort(
            (TeacherAttendanceRecord a, TeacherAttendanceRecord b) =>
                a.studentName.compareTo(b.studentName),
          );

    final List<String> memberIds = snapshots[1].docs
        .where(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              _clean(doc.data()['status']).toLowerCase() == 'active',
        )
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              _clean(doc.data()['studentId']),
        )
        .where((String id) => id.isNotEmpty)
        .toList();

    final Set<String> allStudentIds = <String>{
      ...memberIds,
      ...records.map((TeacherAttendanceRecord record) => record.studentId),
    };

    final Map<String, TeacherStudent> studentMap = <String, TeacherStudent>{};
    for (final List<String> chunk in _chunks(allStudentIds.toList())) {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _students(
        context.academyId,
      ).where(FieldPath.documentId, whereIn: chunk).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        studentMap[doc.id] = _mapStudent(doc.id, doc.data(), <String>[]);
      }
    }

    final List<TeacherStudent> roster =
        allStudentIds.map((String id) {
          final TeacherStudent? student = studentMap[id];
          if (student != null) return student;
          String name = 'طالب';
          for (final TeacherAttendanceRecord record in records) {
            if (record.studentId == id && record.studentName.isNotEmpty) {
              name = record.studentName;
              break;
            }
          }
          return TeacherStudent(
            id: id,
            name: name,
            studentNumber: id,
            phone: '',
            guardian: '',
            guardianPhone: '',
            address: '',
            notes: '',
            groupIds: <String>[lesson.groupId],
            status: 'active',
          );
        }).toList()..sort(
          (TeacherStudent a, TeacherStudent b) => a.name.compareTo(b.name),
        );

    return TeacherLessonRoster(students: roster, records: records);
  }

  Future<void> saveLessonAttendance({
    required TeacherContext context,
    required TeacherLesson lesson,
    required List<TeacherAttendanceDraftRow> rows,
    required String lessonNotes,
  }) async {
    if (!lesson.isEditable) {
      throw const ServerException(message: TeacherStrings.attendanceLocked);
    }
    if (rows.isEmpty) {
      throw const ServerException(message: TeacherStrings.rosterEmptyTitle);
    }

    int present = 0;
    int absent = 0;
    int late = 0;
    final WriteBatch batch = _firestore.batch();
    final FieldValue timestamp = FieldValue.serverTimestamp();
    final String trimmedLessonNotes = lessonNotes.trim();

    for (final TeacherAttendanceDraftRow row in rows) {
      switch (row.status) {
        case TeacherAttendanceStatus.present:
          present += 1;
        case TeacherAttendanceStatus.absent:
          absent += 1;
        case TeacherAttendanceStatus.late:
          late += 1;
        case TeacherAttendanceStatus.notRecorded:
          break;
      }
      final String id = '${lesson.id}_${row.studentId}';
      batch.set(_attendance(context.academyId).doc(id), <String, dynamic>{
        'id': id,
        'academyId': context.academyId,
        'lessonId': lesson.id,
        'groupId': lesson.groupId,
        'groupName': lesson.groupName,
        'studentId': row.studentId,
        'studentName': row.studentName,
        'status': row.status.value,
        'date': lesson.dateString,
        'notes': row.notes.trim(),
        'recordedBy': context.uid,
        'recordedAt': timestamp,
        'updatedBy': context.uid,
        'updatedAt': timestamp,
      }, SetOptions(merge: true));
    }

    batch.update(_lessons(context.academyId).doc(lesson.id), <String, dynamic>{
      'isAttendanceRecorded': true,
      'presentCount': present,
      'absentCount': absent,
      'lateCount': late,
      'status': 'completed',
      'notes': trimmedLessonNotes,
      'updatedAt': timestamp,
    });

    await batch.commit();
  }

  Future<void> saveStudentFollowUpNote({
    required TeacherContext context,
    required TeacherLesson lesson,
    required TeacherStudent student,
    required String notes,
  }) async {
    if (!lesson.isEditable) {
      throw const ServerException(message: TeacherStrings.attendanceLocked);
    }
    final String id = '${lesson.id}_${student.id}';
    final DocumentReference<Map<String, dynamic>> reference = _attendance(
      context.academyId,
    ).doc(id);
    final String trimmed = notes.trim();
    final DocumentSnapshot<Map<String, dynamic>> existing = await reference
        .get();

    if (existing.exists) {
      await reference.update(<String, dynamic>{
        'notes': trimmed,
        'updatedBy': context.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    await reference.set(<String, dynamic>{
      'id': id,
      'academyId': context.academyId,
      'lessonId': lesson.id,
      'groupId': lesson.groupId,
      'groupName': lesson.groupName,
      'studentId': student.id,
      'studentName': student.name,
      'status': 'notRecorded',
      'date': lesson.dateString,
      'notes': trimmed,
      'recordedBy': context.uid,
      'recordedAt': FieldValue.serverTimestamp(),
      'updatedBy': context.uid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<TeacherAttendanceRecord>> listStudentAttendance({
    required TeacherContext context,
    required String studentId,
    required Set<String> teacherLessonIds,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _attendance(
      context.academyId,
    ).where('studentId', isEqualTo: studentId).limit(200).get();

    final List<TeacherAttendanceRecord> rows =
        snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                  _mapAttendance(doc.id, doc.data()),
            )
            .where(
              (TeacherAttendanceRecord record) =>
                  teacherLessonIds.contains(record.lessonId),
            )
            .toList()
          ..sort((TeacherAttendanceRecord a, TeacherAttendanceRecord b) {
            final int byDate = b.date.compareTo(a.date);
            if (byDate != 0) return byDate;
            return b.id.compareTo(a.id);
          });
    return rows;
  }

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  Future<UpdatedTeacherProfile> updateTeacherProfile({
    required TeacherContext context,
    required String name,
    required String phone,
    required String address,
    required String specialty,
    Uint8List? photoBytes,
    String? photoFileName,
    bool removePhoto = false,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.length < 3) {
      throw const ServerException(message: TeacherStrings.nameRequired);
    }

    final DocumentReference<Map<String, dynamic>> teacherRef = _teachers(
      context.academyId,
    ).doc(context.teacherId);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await teacherRef
        .get();
    if (!snapshot.exists) {
      throw const ServerException(message: TeacherStrings.profileMissing);
    }
    final Map<String, dynamic> existing =
        snapshot.data() ?? <String, dynamic>{};
    final String previousPhotoPath = _clean(existing['photoPath']);

    String photoUrl = _clean(existing['photoUrl']);
    String photoPath = previousPhotoPath;
    String uploadedPath = '';

    try {
      if (removePhoto) {
        photoUrl = '';
        photoPath = '';
      } else if (photoBytes != null) {
        if (photoBytes.isEmpty) {
          throw const ServerException(message: TeacherStrings.photoEmpty);
        }
        if (photoBytes.length > _maxPhotoBytes) {
          throw const ServerException(message: TeacherStrings.photoTooLarge);
        }
        final String extension = _photoExtension(photoFileName ?? '');
        final String storagePath =
            'academies/${context.academyId}/teachers/${context.teacherId}'
            '/profile/photo_${DateTime.now().millisecondsSinceEpoch}.$extension';
        final String contentType = switch (extension) {
          'png' => 'image/png',
          'webp' => 'image/webp',
          _ => 'image/jpeg',
        };
        final Reference objectRef = _storage.ref().child(storagePath);
        await objectRef.putData(
          photoBytes,
          SettableMetadata(contentType: contentType),
        );
        photoUrl = await objectRef.getDownloadURL();
        photoPath = storagePath;
        uploadedPath = storagePath;
      }

      await teacherRef.update(<String, dynamic>{
        'name': cleanName,
        'phone': phone.trim(),
        'address': address.trim(),
        'specialty': specialty.trim(),
        'photoUrl': photoUrl,
        'photoPath': photoPath,
        'imageUrl': photoUrl,
        'imagePath': photoPath,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      if (uploadedPath.isNotEmpty) {
        await _deleteStorageObjectSilently(uploadedPath);
      }
      rethrow;
    }

    // Keep the mirrored auth profile document in sync when rules allow it.
    try {
      await _firestore.collection('users').doc(context.uid).update(
        <String, dynamic>{
          'name': cleanName,
          'photoUrl': photoUrl,
          'photoPath': photoPath,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
    } catch (_) {
      // The teacher document is the source of truth for the workspace header.
    }

    if ((removePhoto || uploadedPath.isNotEmpty) &&
        previousPhotoPath.isNotEmpty &&
        previousPhotoPath != uploadedPath) {
      await _deleteStorageObjectSilently(previousPhotoPath);
    }

    return UpdatedTeacherProfile(
      name: cleanName,
      phone: phone.trim(),
      address: address.trim(),
      specialty: specialty.trim(),
      photoUrl: photoUrl,
      photoPath: photoPath,
    );
  }

  String _photoExtension(String fileName) {
    final String trimmed = fileName.trim();
    final String extension = trimmed.contains('.')
        ? trimmed.split('.').last.toLowerCase()
        : '';
    if (!_photoExtensions.contains(extension)) {
      throw const ServerException(message: TeacherStrings.photoInvalid);
    }
    return extension;
  }

  Future<void> _deleteStorageObjectSilently(String path) async {
    final String trimmed = path.trim();
    if (trimmed.isEmpty) return;
    try {
      await _storage.ref().child(trimmed).delete();
    } catch (_) {
      // Best-effort cleanup only.
    }
  }

  // ---------------------------------------------------------------------------
  // Notifications
  // ---------------------------------------------------------------------------

  Stream<List<TeacherNotification>> watchTeacherNotifications({
    required String academyId,
    required String teacherUid,
  }) {
    if (academyId.isEmpty || teacherUid.isEmpty) {
      return Stream<List<TeacherNotification>>.value(
        const <TeacherNotification>[],
      );
    }
    return _teacherNotifications(academyId)
        .where('teacherUid', isEqualTo: teacherUid)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final List<TeacherNotification> rows =
              snapshot.docs
                  .map(
                    (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                        _mapNotification(doc.id, doc.data(), academyId),
                  )
                  .toList()
                ..sort((TeacherNotification a, TeacherNotification b) {
                  final int aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
                  final int bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
                  return bTime.compareTo(aTime);
                });
          return rows.take(100).toList();
        });
  }

  Future<void> markNotificationRead({
    required String academyId,
    required String notificationId,
  }) async {
    await _teacherNotifications(academyId).doc(notificationId).update(
      <String, dynamic>{'isRead': true, 'readAt': FieldValue.serverTimestamp()},
    );
  }

  Future<void> markNotificationsRead({
    required String academyId,
    required List<String> notificationIds,
  }) async {
    if (notificationIds.isEmpty) return;
    final FieldValue timestamp = FieldValue.serverTimestamp();
    for (final List<String> chunk in _chunks(notificationIds)) {
      final WriteBatch batch = _firestore.batch();
      for (final String id in chunk) {
        batch.update(
          _teacherNotifications(academyId).doc(id),
          <String, dynamic>{'isRead': true, 'readAt': timestamp},
        );
      }
      await batch.commit();
    }
  }

  Future<void> deleteNotification({
    required String academyId,
    required String notificationId,
  }) async {
    await _teacherNotifications(academyId).doc(notificationId).delete();
  }

  // ---------------------------------------------------------------------------
  // Mapping
  // ---------------------------------------------------------------------------

  TeacherInfo _mapTeacher(String id, Map<String, dynamic> data) {
    return TeacherInfo(
      id: id,
      uid: _clean(data['uid']),
      name: _clean(data['name']),
      email: _clean(data['email']),
      phone: _clean(data['phone']),
      specialty: _clean(data['specialty']),
      address: _clean(data['address']),
      status: _recordStatus(data['status']),
      photoUrl: _clean(data['photoUrl']).isNotEmpty
          ? _clean(data['photoUrl'])
          : _clean(data['imageUrl']),
      photoPath: _clean(data['photoPath']).isNotEmpty
          ? _clean(data['photoPath'])
          : _clean(data['imagePath']),
      updatedAt: _asDate(data['updatedAt']),
    );
  }

  TeacherAcademy _mapAcademy(String id, Map<String, dynamic> data) {
    final bool suspended =
        _asBool(data['manualSuspension']) ||
        _clean(data['status']).toLowerCase() == 'suspended';
    return TeacherAcademy(
      id: id,
      name: _clean(data['name']),
      logoUrl: _clean(data['logoUrl']),
      status: _clean(data['status']).isNotEmpty
          ? _clean(data['status'])
          : 'active',
      subscriptionStatus: _clean(data['subscriptionStatus']).isNotEmpty
          ? _clean(data['subscriptionStatus'])
          : 'active',
      manualSuspension: suspended,
      end:
          _asDate(data['subscriptionEnd']) ??
          _asDate(data['end']) ??
          _asDate(data['subscriptionEndsAt']),
    );
  }

  TeacherGroup _mapGroup(String id, Map<String, dynamic> data) {
    return TeacherGroup(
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
      teacherIds: _stringList(data['teacherIds']),
      legacySchedule: _clean(data['schedule']),
    );
  }

  List<TeacherWorkingDay> _mapWorkingDays(Object? raw) {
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

    final Map<String, TeacherWorkingDay> parsed = <String, TeacherWorkingDay>{};
    if (raw is List) {
      for (final Object? item in raw) {
        if (item is! Map) continue;
        final Map<Object?, Object?> record = item;
        final String day = _clean(record['day']).toLowerCase();
        if (day.isEmpty) continue;
        parsed[day] = TeacherWorkingDay(
          day: day,
          isAvailable: record['isAvailable'] == true,
          startTime: _asInt(record['startTime'], defaultStart),
          endTime: _asInt(record['endTime'], defaultEnd),
        );
      }
    }

    final bool hasStoredSchedule = parsed.isNotEmpty;
    return canonical.map((String day) {
      final TeacherWorkingDay? existing = parsed[day];
      if (existing != null) return existing;
      return TeacherWorkingDay(
        day: day,
        isAvailable: !hasStoredSchedule && defaultAvailable.contains(day),
        startTime: defaultStart,
        endTime: defaultEnd,
      );
    }).toList();
  }

  TeacherStudent _mapStudent(
    String id,
    Map<String, dynamic> data,
    List<String> groupIds,
  ) {
    final String studentNumber = _clean(data['studentNumber']);
    final String studentCode = _clean(data['studentCode']);
    final String parentPhone = _clean(data['parentPhone']).isNotEmpty
        ? _clean(data['parentPhone'])
        : _clean(data['guardianPhone']);
    final String fullName = _clean(data['fullName']);
    return TeacherStudent(
      id: id,
      name: fullName.isNotEmpty ? fullName : _clean(data['name']),
      studentNumber: studentNumber.isNotEmpty
          ? studentNumber
          : (studentCode.isNotEmpty ? studentCode : id),
      phone: _clean(data['phone']),
      guardian: _clean(data['guardianName']).isNotEmpty
          ? _clean(data['guardianName'])
          : _clean(data['guardian']),
      guardianPhone: parentPhone,
      address: _clean(data['address']),
      notes: _clean(data['notes']),
      groupIds: List<String>.unmodifiable(groupIds),
      status: _recordStatus(data['status']),
    );
  }

  TeacherLesson _mapLesson(String id, Map<String, dynamic> data) {
    String dateString = _clean(data['dateString']);
    if (dateString.isEmpty) {
      final Object? rawDate = data['date'] ?? data['dateTimestamp'];
      if (rawDate is String) {
        dateString = rawDate.trim();
      } else {
        final DateTime? parsed = _asDate(rawDate);
        if (parsed != null) dateString = teacherDateString(parsed);
      }
    }
    String dayOfWeek = _clean(data['dayOfWeek']).toLowerCase();
    if (dayOfWeek.isEmpty) {
      final DateTime? parsed = TeacherFormatters.parseDateString(dateString);
      if (parsed != null) {
        dayOfWeek = TeacherFormatters.dayKeyOf(parsed);
      }
    }
    return TeacherLesson(
      id: id,
      groupId: _clean(data['groupId']),
      groupName: _clean(data['groupName']).isNotEmpty
          ? _clean(data['groupName'])
          : _clean(data['group']),
      subject: _clean(data['subject']).isNotEmpty
          ? _clean(data['subject'])
          : _clean(data['title']),
      dateString: dateString,
      dayOfWeek: dayOfWeek,
      startTime: _asInt(data['startTime']),
      endTime: _asInt(data['endTime']),
      location: _clean(data['location']),
      status: TeacherLessonStatus.fromValue(data['status']),
      isAttendanceRecorded: _asBool(data['isAttendanceRecorded']),
      presentCount: _asInt(data['presentCount']),
      absentCount: _asInt(data['absentCount']),
      lateCount: _asInt(data['lateCount']),
      notes: _clean(data['notes']),
    );
  }

  TeacherAttendanceRecord _mapAttendance(String id, Map<String, dynamic> data) {
    return TeacherAttendanceRecord(
      id: id,
      lessonId: _clean(data['lessonId']),
      groupId: _clean(data['groupId']),
      groupName: _clean(data['groupName']),
      studentId: _clean(data['studentId']),
      studentName: _clean(data['studentName']),
      status: TeacherAttendanceStatus.fromValue(data['status']),
      date: _clean(data['date']),
      notes: _clean(data['notes']),
    );
  }

  TeacherNotification _mapNotification(
    String id,
    Map<String, dynamic> data,
    String fallbackAcademyId,
  ) {
    return TeacherNotification(
      id: id,
      academyId: _clean(data['academyId']).isNotEmpty
          ? _clean(data['academyId'])
          : fallbackAcademyId,
      title: _clean(data['title']),
      message: _clean(data['message']),
      type: _clean(data['type']).isNotEmpty ? _clean(data['type']) : 'general',
      isRead: data['isRead'] == true,
      senderName: _clean(data['senderName']).isNotEmpty
          ? _clean(data['senderName'])
          : TeacherStrings.senderAdmin,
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
          TeacherFormatters.parseDateString(trimmed);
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
