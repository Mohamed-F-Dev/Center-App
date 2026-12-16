/// Arabic UI copy for the mobile parent/student portal.
class StudentStrings {
  StudentStrings._();

  // Navigation / top bar
  static const String workspace = 'بوابة ولي الأمر والطالب';
  static const String navHome = 'الرئيسية';
  static const String navAttendance = 'الحضور';
  static const String navSchedule = 'الجدول';
  static const String navFinance = 'المالية';
  static const String navAccount = 'حسابي';
  static const String refresh = 'تحديث البيانات';
  static const String studentCodeLabel = 'كود الطالب';
  static const String greeting = 'أهلاً';
  static const String studentFallback = 'الطالب';

  // Common
  static const String retry = 'إعادة المحاولة';
  static const String close = 'إغلاق';
  static const String cancel = 'إلغاء';
  static const String loading = 'جارٍ التحميل...';
  static const String genericError = 'تعذر إكمال العملية. حاول مرة أخرى.';
  static const String today = 'اليوم';
  static const String tomorrow = 'غداً';
  static const String yesterday = 'أمس';
  static const String all = 'الكل';
  static const String viewAll = 'عرض الكل';
  static const String noData = '—';
  static const String logout = 'تسجيل الخروج';
  static const String logoutConfirmTitle = 'تسجيل الخروج';
  static const String logoutConfirmMessage =
      'هل تريد تسجيل الخروج من حساب الطالب؟';
  static const String copyright = '© 2026 دفتر — جميع الحقوق محفوظة';

  // Access / load states
  static const String loadFailed = 'تعذر تحميل بوابة الطالب';
  static const String loadFailedHint =
      'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.';
  static const String accessBlocked = 'تم إيقاف الوصول مؤقتاً';
  static const String blockedSubscription =
      'اشتراك السنتر منتهي أو موقوف حالياً. تواصل مع إدارة السنتر أو المنصة لاستعادة الخدمة.';
  static const String blockedStudent =
      'تم إيقاف حساب الطالب. تواصل مع إدارة السنتر لإعادة تفعيله.';
  static const String sessionExpired =
      'انتهت جلسة الدخول. يرجى تسجيل الدخول من جديد.';
  static const String notStudentAccount =
      'هذا الحساب غير مرتبط بحساب طالب في أي سنتر.';
  static const String studentProfileMissing =
      'ملف الطالب غير موجود. تواصل مع إدارة السنتر.';
  static const String studentLinkMissing =
      'تعذر ربط حساب الدخول بملف الطالب. تواصل مع إدارة السنتر.';
  static const String academyMissing = 'بيانات السنتر غير موجودة.';

  // Status labels
  static const String lessonScheduled = 'مجدولة';
  static const String lessonInProgress = 'جارية الآن';
  static const String lessonCompleted = 'مكتملة';
  static const String lessonCancelled = 'ملغاة';
  static const String lessonHoliday = 'عطلة';
  static const String statusPresent = 'حاضر';
  static const String statusAbsent = 'غائب';
  static const String statusLate = 'متأخر';
  static const String statusNotRecorded = 'لم يُسجّل';
  static const String studentActive = 'نشط';
  static const String studentInactive = 'غير نشط';
  static const String studentPending = 'قيد الانتظار';

  // Home tab
  static const String statAttendanceRate = 'نسبة الحضور';
  static const String statAttendanceHint = 'من الحصص';
  static const String statAbsences = 'الغياب';
  static const String statAbsenceHint = 'تأخير {count}';
  static const String statAbsenceNoLate = 'بدون تأخير';
  static const String statUpcoming = 'الحصص القادمة';
  static const String statUpcomingHint = 'حصة قادمة';
  static const String statUpcomingNone = 'لا توجد حصص';
  static const String statDue = 'مستحق هذا الشهر';
  static const String statDuePaidPrefix = 'مدفوع {amount}';
  static const String statDueNone = 'لا توجد رسوم';
  static const String nextLessonTitle = 'الحصة القادمة';
  static const String nextLessonEmptyTitle = 'لا توجد حصص قادمة';
  static const String nextLessonEmptyMessage =
      'ستظهر هنا أقرب حصة مجدولة لمجموعاتك.';
  static const String todayLessonsTitle = 'حصص اليوم';
  static const String todayLessonsEmptyTitle = 'لا توجد حصص اليوم';
  static const String todayLessonsEmptyMessage =
      'لا توجد حصص مجدولة اليوم، استمتع بوقتك.';
  static const String notesTitle = 'ملاحظات المدرس';
  static const String notesSubtitle = 'آخر ملاحظات المتابعة من المدرسين';
  static const String notesEmptyTitle = 'لا توجد ملاحظات حالياً';
  static const String notesEmptyMessage =
      'ستظهر هنا ملاحظات المدرس على الحضور والمتابعة.';
  static const String groupsTitle = 'مجموعاتي';
  static const String groupsSubtitle = 'المجموعات المسجلة بها';
  static const String groupsEmptyTitle = 'لا توجد مجموعات';
  static const String groupsEmptyMessage =
      'تواصل مع إدارة السنتر لتسجيلك في المجموعات.';
  static const String noLocation = 'بدون قاعة';
  static const String lessonsCountSuffix = 'حصة';
  static const String groupsCountSuffix = 'مجموعة';
  static const String sessionsCountSuffix = 'حصة';
  static const String notesCountSuffix = 'ملاحظة';

  // Attendance tab
  static const String attendanceTitle = 'سجل الحضور';
  static const String attendanceSubtitle = 'حضور وغياب الطالب في الحصص';
  static const String filterPresent = 'حاضر';
  static const String filterAbsent = 'غائب';
  static const String filterLate = 'متأخر';
  static const String recordedSessions = '{count} حصة مسجلة';
  static const String noAttendanceTitle = 'لا يوجد سجل حضور بعد';
  static const String noAttendanceMessage =
      'سيظهر السجل هنا بعد رصد حضور الطالب في الحصص.';
  static const String noFilteredTitle = 'لا توجد سجلات مطابقة';
  static const String noFilteredMessage = 'جرّب اختيار حالة أخرى.';
  static const String teacherNoteLabel = 'ملاحظة المدرس';
  static const String attendanceNoteHint =
      'ملاحظات المتابعة التي يكتبها المدرس تظهر هنا.';

  // Schedule tab
  static const String scheduleTitle = 'الجدول الأسبوعي';
  static const String scheduleSubtitle = 'مواعيد مجموعاتك والحصص القادمة';
  static const String statGroups = 'مجموعاتي';
  static const String statWeeklySessions = 'حصص أسبوعية';
  static const String statTodaySessions = 'حصص اليوم';
  static const String statActiveDays = 'أيام نشطة';
  static const String statActiveDaysHint = 'أيام بها حصص';
  static const String allDays = 'كل الأيام';
  static const String todayBadge = 'اليوم';
  static const String noSessionsTitle = 'لا توجد حصص مجدولة';
  static const String noSessionsMessage =
      'ستظهر مواعيد مجموعاتك هنا عند جدولتها من إدارة السنتر.';
  static const String noDaySessions = 'لا توجد حصص في هذا اليوم';
  static const String noDaySessionsMessage =
      'جرّب يوماً آخر أو اعرض كل الأيام.';
  static const String upcomingTitle = 'الحصص القادمة';
  static const String upcomingSubtitle = 'الحصص المجدولة القادمة';
  static const String upcomingEmptyTitle = 'لا توجد حصص قادمة';
  static const String upcomingEmptyMessage =
      'ستظهر الحصص القادمة هنا عند جدولتها.';
  static const String groupDetailsTitle = 'تفاصيل المجموعة';
  static const String subjectLabel = 'المادة';
  static const String weeklyScheduleLabel = 'المواعيد الأسبوعية';
  static const String locationLabel = 'القاعة';
  static const String monthlyFeeLabel = 'الرسوم الشهرية';
  static const String noWeeklySchedule = 'لا يوجد موعد أسبوعي';
  static const String lessonStatusLabel = 'حالة الحصة';

  // Finance tab
  static const String financeTitle = 'المالية';
  static const String financeSubtitle = 'الرسوم والمدفوعات';
  static const String monthDuesTitle = 'رسوم {month}';
  static const String monthDuesSubtitle = 'ملخص مستحقات الشهر الحالي';
  static const String requiredTotal = 'المطلوب';
  static const String paidTotal = 'المدفوع';
  static const String remainingTotal = 'المتبقي';
  static const String paymentPaid = 'مدفوع';
  static const String paymentPartial = 'سداد جزئي';
  static const String paymentUnpaid = 'غير مدفوع';
  static const String noDuesTitle = 'لا توجد رسوم مستحقة';
  static const String noDuesMessage = 'لم تُحدد رسوم شهرية لمجموعاتك حالياً.';
  static const String noDuesForMonth = 'لا توجد رسوم مستحقة لهذا الشهر';
  static const String groupDuesSubtitle = 'تفاصيل الرسوم لكل مجموعة';
  static const String paymentsHistoryTitle = 'سجل المدفوعات';
  static const String paymentsHistorySubtitle = 'جميع المدفوعات المسجلة';
  static const String noPaymentsTitle = 'لا توجد مدفوعات مسجلة';
  static const String noPaymentsMessage =
      'ستظهر الدفعات هنا بعد تسجيلها من إدارة السنتر.';
  static const String paymentsCountSuffix = 'دفعة';
  static const String paymentDateLabel = 'تاريخ الدفع';
  static const String paymentMethodLabel = 'طريقة الدفع';
  static const String totalPaidLabel = 'إجمالي المدفوع';
  static const String totalPaidHint = 'من بداية الاشتراك';
  static const String ofAmount = 'من {amount}';

  // Account tab
  static const String accountTitle = 'حسابي';
  static const String accountSubtitle = 'بيانات الطالب وولي الأمر';
  static const String studentInfoTitle = 'بيانات الطالب';
  static const String guardianInfoTitle = 'بيانات ولي الأمر';
  static const String accountInfoTitle = 'بيانات الحساب';
  static const String nameLabel = 'الاسم';
  static const String codeLabel = 'كود الطالب';
  static const String statusLabel = 'الحالة';
  static const String groupsLabel = 'المجموعات';
  static const String guardianNameLabel = 'ولي الأمر';
  static const String guardianPhoneLabel = 'هاتف ولي الأمر';
  static const String addressLabel = 'العنوان';
  static const String birthDateLabel = 'تاريخ الميلاد';
  static const String genderLabel = 'النوع';
  static const String genderMale = 'ذكر';
  static const String genderFemale = 'أنثى';
  static const String emailLabel = 'بريد الدخول';
  static const String academyLabel = 'السنتر';
  static const String academyPhoneLabel = 'هاتف السنتر';
  static const String academyAddressLabel = 'عنوان السنتر';
  static const String readOnlyNote =
      'بيانات الطالب وولي الأمر تُدار بواسطة إدارة السنتر.';
  static const String callGuardian = 'اتصال بولي الأمر';
  static const String callAcademy = 'اتصال بالسنتر';
  static const String callFailed = 'تعذر فتح تطبيق الهاتف.';
  static const String studentDetailsTitle = 'بيانات الطالب';
  static const String academicSummary = 'الملخص الدراسي';
  static const String statRecordedLessons = 'حصص مسجلة';
  static const String statGroupsCount = 'المجموعات';
  static const String statTotalPaid = 'إجمالي المدفوع';
  static const String noGuardianPhone = 'لا يوجد رقم هاتف';
}
