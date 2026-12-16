/// Arabic UI copy for the mobile teacher workspace.
class TeacherStrings {
  TeacherStrings._();

  // Navigation / top bar
  static const String workspace = 'مساحة المدرس';
  static const String navToday = 'الرئيسية';
  static const String navAttendance = 'الحضور';
  static const String navStudents = 'الطلاب';
  static const String navSchedule = 'الجدول';
  static const String navAccount = 'حسابي';

  static const String greeting = 'أهلاً';
  static const String teacherFallback = 'المدرس';

  // Common
  static const String retry = 'إعادة المحاولة';
  static const String close = 'إغلاق';
  static const String cancel = 'إلغاء';
  static const String save = 'حفظ';
  static const String saving = 'جارٍ الحفظ...';
  static const String today = 'اليوم';
  static const String yesterday = 'أمس';
  static const String all = 'الكل';
  static const String loading = 'جارٍ التحميل...';
  static const String genericError = 'تعذر إكمال العملية. حاول مرة أخرى.';
  static const String logout = 'تسجيل الخروج';
  static const String loggingOut = 'جارٍ تسجيل الخروج...';
  static const String logoutConfirmTitle = 'تسجيل الخروج';
  static const String logoutConfirmMessage =
      'هل تريد تسجيل الخروج من حسابك الحالي؟';
  static const String copyright = '© 2026 دفتر — جميع الحقوق محفوظة';

  // Access / load states
  static const String loadFailed = 'تعذر تحميل مساحة المدرس';
  static const String loadFailedHint =
      'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.';
  static const String accessBlocked = 'تم إيقاف الوصول مؤقتاً';
  static const String blockedSubscription =
      'اشتراك السنتر منتهي أو موقوف حالياً. تواصل مع إدارة السنتر أو المنصة لاستعادة الخدمة.';
  static const String blockedTeacher =
      'تم تعطيل حساب المدرس. تواصل مع إدارة السنتر لإعادة تفعيله.';
  static const String sessionExpired =
      'انتهت جلسة الدخول. يرجى تسجيل الدخول من جديد.';
  static const String notTeacherAccount =
      'هذا الحساب غير مرتبط بمساحة مدرس في أي سنتر.';
  static const String teacherProfileMissing =
      'ملف المدرس غير موجود. تواصل مع إدارة السنتر.';
  static const String teacherLinkMissing =
      'تعذر ربط حساب الدخول بملف المدرس. تواصل مع إدارة السنتر.';
  static const String academyMissing = 'بيانات السنتر غير موجودة.';
  static const String profileMissing = 'لم يتم العثور على حساب المدرس.';

  // Today tab
  static const String todayLessons = 'حصص اليوم';
  static const String todayEmptyTitle = 'لا توجد حصص اليوم';
  static const String todayEmptyMessage = 'ستظهر هنا حصصك المجدولة لهذا اليوم.';
  static const String statTodayLessons = 'حصص اليوم';
  static const String statGroups = 'المجموعات';
  static const String statStudents = 'الطلاب';
  static const String statPending = 'بانتظار الحضور';
  static const String pendingTodo = 'بحاجة إلى رصد';
  static const String pendingDone = 'كل شيء محدّث';
  static const String statStudentsHint = 'طالب في مجموعاتك';
  static const String statGroupsHint = 'مجموعة مسندة إليك';
  static const String groupsTitle = 'المجموعات';
  static const String groupsSubtitle = 'المجموعات المسندة إليك';
  static const String noGroups = 'لا توجد مجموعات';
  static const String noGroupsMessage =
      'تواصل مع إدارة السنتر لإسناد المجموعات إليك.';
  static const String upcomingTitle = 'الحصص القادمة';
  static const String upcomingSubtitle = 'أقرب الحصص المجدولة';
  static const String upcomingEmptyTitle = 'لا توجد حصص قادمة';
  static const String upcomingEmptyMessage =
      'ستظهر الحصص القادمة هنا عند جدولتها.';
  static const String openAttendance = 'رصد الحضور';
  static const String viewAttendance = 'عرض السجل';
  static const String attendanceDone = 'تم رصد الحضور';
  static const String attendancePending = 'لم يُرصد بعد';
  static const String reportsAction = 'التقارير';
  static const String noSchedule = 'لا يوجد موعد أسبوعي';
  static const String noLocation = 'بدون قاعة';
  static const String studentsCountSuffix = 'طالب';
  static const String groupsCountSuffix = 'مجموعة';

  // Attendance tab
  static const String attendanceTitle = 'الحضور والغياب';
  static const String attendanceSubtitle = 'رصد حضور وغياب طلاب مجموعاتك';
  static const String filterToday = 'اليوم';
  static const String filterPending = 'بانتظار الرصد';
  static const String filterAll = 'الكل';
  static const String searchLessonHint = 'ابحث باسم المجموعة أو المادة...';
  static const String noLessons = 'لا توجد حصص';
  static const String noLessonsMessage =
      'ستظهر الحصص هنا بعد جدولتها من إدارة السنتر.';
  static const String selectLessonHint =
      'اختر حصة من الأعلى لعرض طلابها ورصد حضورهم.';
  static const String allPresent = 'تحديد الكل حاضر';
  static const String searchStudentHint = 'ابحث باسم الطالب أو رقمه...';
  static const String rosterEmptyTitle = 'لا يوجد طلاب في هذه الحصة';
  static const String rosterEmptyMessage =
      'لم يتم تسجيل طلاب نشطين في مجموعة هذه الحصة.';
  static const String noResults = 'لا توجد نتائج مطابقة';
  static const String noResultsMessage = 'جرّب كلمة بحث أخرى.';
  static const String lessonNoteLabel = 'ملاحظة الحصة (اختياري)';
  static const String lessonNoteHint =
      'مثال: تم حل الواجب أو مراجعة الدرس السابق...';
  static const String studentNoteTitle = 'ملاحظة متابعة الطالب';
  static const String studentNoteHint = 'اكتب ملاحظة قصيرة عن الطالب...';
  static const String saveAttendance = 'حفظ الحضور';
  static const String attendanceSaved = 'تم حفظ الحضور بنجاح';
  static const String attendanceSaveFailed = 'تعذر حفظ الحضور';
  static const String attendanceLockedCompleted =
      'تم حفظ الحضور وإغلاق هذه الحصة.';
  static const String attendanceLocked =
      'لا يمكن رصد الحضور إلا للحصص المجدولة أو الجارية.';
  static const String loadingRoster = 'جارٍ تحميل طلاب الحصة...';
  static const String markOneStudent = 'حدّد حضور طالب واحد على الأقل';
  static const String notesLabel = 'ملاحظة';
  static const String addNote = 'إضافة ملاحظة للطالب';
  static const String editNote = 'تعديل ملاحظة الطالب';
  static const String noteClearedHint = 'اترك الحقل فارغاً لحذف الملاحظة.';
  static const String retryRoster = 'إعادة تحميل الطلاب';
  static const String rosterLoadFailed = 'تعذر تحميل طلاب الحصة';
  static const String closingLessonHint =
      'بعد الحفظ تُغلق الحصة تلقائياً ويُسجّل الحضور في التقارير.';
  static const String lessonLabel = 'حصة';
  static const String noMatchingLessons = 'لا توجد حصص مطابقة';
  static const String searchList = 'بحث';

  // Students tab
  static const String studentsTitle = 'الطلاب';
  static const String studentsSubtitle = 'طلاب مجموعاتك وبيانات المتابعة';
  static const String searchStudentsHint =
      'ابحث بالاسم أو الهاتف أو رقم الطالب...';
  static const String allStudents = 'كل الطلاب';
  static const String noStudentsTitle = 'لا يوجد طلاب';
  static const String noStudentsMessage =
      'سيظهر الطلاب بعد إضافتهم إلى مجموعاتك من إدارة السنتر.';
  static const String studentStatusActive = 'نشط';
  static const String studentStatusPending = 'قيد الانتظار';
  static const String studentStatusInactive = 'غير نشط';
  static const String guardian = 'ولي الأمر';
  static const String guardianPhone = 'هاتف ولي الأمر';
  static const String studentAddress = 'العنوان';
  static const String groupsLabel = 'المجموعات';
  static const String existingNotes = 'ملاحظات إدارية';
  static const String studentDetails = 'بيانات الطالب';
  static const String followUp = 'متابعة الطالب';
  static const String followUpHint =
      'اختر الحصة واكتب ملاحظة قصيرة تظهر في سجل الطالب.';
  static const String selectLesson = 'اختر حصة';
  static const String selectLessonLabel = 'الحصة';
  static const String saveNote = 'حفظ الملاحظة';
  static const String noteSaved = 'تم حفظ الملاحظة';
  static const String noteSaveFailed = 'تعذر حفظ الملاحظة';
  static const String noEditableLesson =
      'لا توجد حصص مجدولة أو جارية لهذا الطالب لإضافة متابعة عليها.';
  static const String attendanceHistory = 'سجل الحضور';
  static const String noHistoryTitle = 'لا يوجد سجل حضور بعد';
  static const String noHistoryMessage =
      'سيظهر السجل بعد رصد حضور الطالب في الحصص.';
  static const String historyLoading = 'جارٍ تحميل سجل الحضور...';
  static const String historyLoadFailed = 'تعذر تحميل سجل الحضور';
  static const String attendanceRate = 'نسبة الحضور';
  static const String recordedSessions = 'حصة مسجلة';
  static const String callGuardian = 'اتصال بولي الأمر';
  static const String callFailed = 'تعذر فتح تطبيق الهاتف.';
  static const String studentNumberLabel = 'رقم الطالب';
  static const String noPhone = 'لا يوجد رقم هاتف';

  // Status labels
  static const String statusPresent = 'حاضر';
  static const String statusAbsent = 'غائب';
  static const String statusLate = 'متأخر';
  static const String statusNotRecorded = 'لم يُسجّل';
  static const String lessonScheduled = 'مجدولة';
  static const String lessonInProgress = 'جارية الآن';
  static const String lessonCompleted = 'مكتملة';
  static const String lessonCancelled = 'ملغاة';
  static const String lessonHoliday = 'عطلة';

  // Schedule tab
  static const String scheduleTitle = 'الجدول الأسبوعي';
  static const String scheduleSubtitle = 'مواعيد مجموعاتك والحصص القادمة';
  static const String weeklySessions = 'حصص أسبوعية';
  static const String activeDays = 'أيام نشطة';
  static const String activeDaysHint = 'أيام بها حصص';
  static const String allDays = 'كل الأيام';
  static const String todayBadge = 'اليوم';
  static const String noSessionsTitle = 'لا توجد حصص مجدولة';
  static const String noSessionsMessage =
      'أضف مواعيد للمجموعات لتظهر في جدولك الأسبوعي.';
  static const String noDaySessions = 'لا توجد حصص في هذا اليوم';
  static const String noDaySessionsMessage =
      'جرّب يوماً آخر أو اعرض كل الأيام.';
  static const String searchScheduleHint = 'ابحث باسم المجموعة أو المادة...';
  static const String upcomingLessons = 'الحصص القادمة';

  // Reports page
  static const String reportsTitle = 'التقارير';
  static const String reportsSubtitle = 'ملخص الحضور والحصص المسجلة';
  static const String statRecorded = 'حصص مسجلة';
  static const String recordedOutOf = 'من أصل {count} حصة';
  static const String statAttendanceRate = 'نسبة الحضور';
  static const String attendanceRateHint = 'من الحصص المسجلة';
  static const String statPresent = 'حاضر';
  static const String statAbsent = 'غائب';
  static const String withLateCount = '{count} متأخر';
  static const String groupBreakdown = 'أداء المجموعات';
  static const String groupBreakdownHint = 'نسبة الحضور لكل مجموعة';
  static const String lessonReports = 'سجلات الحصص';
  static const String lessonReportsHint = 'الحصص التي تم رصد حضورها';
  static const String noRecordedTitle = 'لا توجد حصص مسجلة';
  static const String noRecordedMessage =
      'ستظهر التقارير هنا بعد رصد الحضور في الحصص.';
  static const String allGroupsLabel = 'كل المجموعات';
  static const String dateLabel = 'التاريخ';
  static const String statusLabel = 'الحالة';
  static const String lessonsCountSuffix = 'حصة';
  static const String noGroupBreakdown = 'لا توجد مجموعات مسندة إليك.';

  // Account tab
  static const String accountTitle = 'حسابي';
  static const String accountSubtitle = 'بياناتك الشخصية وإعدادات الحساب';
  static const String personalInfo = 'البيانات الشخصية';
  static const String fullName = 'الاسم الكامل';
  static const String fullNameHint = 'أدخل الاسم الكامل';
  static const String phone = 'رقم الهاتف';
  static const String phoneHint = '01xxxxxxxxx';
  static const String specialty = 'التخصص / المادة';
  static const String specialtyHint = 'مثال: رياضيات';
  static const String addressLabel = 'العنوان';
  static const String addressHint = 'المدينة، الشارع...';
  static const String emailLabel = 'البريد الإلكتروني';
  static const String academyLabel = 'السنتر';
  static const String saveProfile = 'حفظ التعديلات';
  static const String savingProfile = 'جارٍ حفظ التعديلات...';
  static const String profileSaved = 'تم حفظ بيانات الحساب';
  static const String profileSaveFailed = 'تعذر حفظ بيانات الحساب';
  static const String nameRequired = 'الاسم يجب أن يكون 3 أحرف على الأقل';
  static const String profilePhoto = 'صورة الحساب';
  static const String changePhoto = 'تغيير الصورة';
  static const String removePhoto = 'إزالة الصورة';
  static const String photoHint = 'PNG أو JPG أو WEBP — بحد أقصى 5 ميجابايت';
  static const String photoInvalid =
      'صيغة الصورة غير مدعومة. استخدم PNG أو JPG أو WEBP.';
  static const String photoTooLarge = 'حجم الصورة أكبر من 5 ميجابايت.';
  static const String photoEmpty = 'ملف الصورة فارغ.';
  static const String accountStatusActive = 'نشط';
  static const String accountStatusInactive = 'غير نشط';
  static const String accountGroups = 'المجموعات';
  static const String accountStudents = 'الطلاب';
  static const String accountLessons = 'الحصص';
  static const String teacherRole = 'مدرس';
  static const String readOnlyNote =
      'البريد الإلكتروني والسنتر يُداران بواسطة إدارة السنتر.';

  // Notifications
  static const String notificationsTitle = 'الإشعارات';
  static const String markAllRead = 'تحديد الكل كمقروء';
  static const String notificationsEmpty = 'لا توجد إشعارات';
  static const String notificationsEmptyMessage =
      'ستظهر إشعارات إدارة السنتر هنا.';
  static const String notificationsError = 'تعذر تحميل الإشعارات';
  static const String notificationDelete = 'حذف الإشعار';
  static const String notificationRemoved = 'تم حذف الإشعار';
  static const String notificationsAllRead = 'تم تحديد جميع الإشعارات كمقروءة';
  static const String notificationsMarkFailed = 'تعذر تحديث حالة الإشعار';
  static const String notificationsBell = 'الإشعارات';
  static const String senderAdmin = 'إدارة السنتر';
  static const String notificationTypeGeneral = 'عام';
  static const String notificationTypeSystem = 'نظام';
  static const String notificationTypeTeacher = 'إداري';
}
