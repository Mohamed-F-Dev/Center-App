import '../../features/teacher/data/models/teacher_models.dart';

/// Arabic-aware formatting helpers shared across the teacher workspace.
class TeacherFormatters {
  TeacherFormatters._();

  /// Display order used by the weekly schedule (Saturday → Friday), matching
  /// the web teacher workspace.
  static const List<String> weekOrder = <String>[
    'saturday',
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
  ];

  static const Map<String, String> dayLabels = <String, String>{
    'monday': 'الاثنين',
    'tuesday': 'الثلاثاء',
    'wednesday': 'الأربعاء',
    'thursday': 'الخميس',
    'friday': 'الجمعة',
    'saturday': 'السبت',
    'sunday': 'الأحد',
  };

  static const Map<String, String> dayShortLabels = <String, String>{
    'monday': 'إثنين',
    'tuesday': 'ثلاثاء',
    'wednesday': 'أربعاء',
    'thursday': 'خميس',
    'friday': 'جمعة',
    'saturday': 'سبت',
    'sunday': 'أحد',
  };

  static const List<String> _weekdayNames = <String>[
    '',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _monthNames = <String>[
    '',
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String dayLabel(String dayKey, {bool short = false}) {
    final String key = dayKey.trim().toLowerCase();
    return (short ? dayShortLabels[key] : dayLabels[key]) ?? dayKey;
  }

  /// Returns the canonical day key (`monday` … `sunday`) for [date].
  static String dayKeyOf(DateTime date) {
    const List<String> keys = <String>[
      '',
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    return keys[date.weekday];
  }

  static String todayString([DateTime? now]) {
    return teacherDateString(now ?? DateTime.now());
  }

  /// `9:00 ص`
  static String formatMinutes(int minutes) {
    final int hour24 = (minutes ~/ 60) % 24;
    final int minute = minutes % 60;
    final bool isPm = hour24 >= 12;
    final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final String minuteStr = minute.toString().padLeft(2, '0');
    return '$hour12:$minuteStr ${isPm ? 'م' : 'ص'}';
  }

  static String formatTimeRange(int start, int end) {
    return '${formatMinutes(start)} - ${formatMinutes(end)}';
  }

  /// Parses `yyyy-MM-dd` (or ISO strings / DD-MM-YYYY) safely.
  static DateTime? parseDateString(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final RegExpMatch? ymd = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})')
        .firstMatch(trimmed);
    if (ymd != null) {
      return DateTime(
        int.parse(ymd.group(1)!),
        int.parse(ymd.group(2)!),
        int.parse(ymd.group(3)!),
      );
    }
    final RegExpMatch? dmy = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$')
        .firstMatch(trimmed);
    if (dmy != null) {
      return DateTime(
        int.parse(dmy.group(3)!),
        int.parse(dmy.group(2)!),
        int.parse(dmy.group(1)!),
      );
    }
    return DateTime.tryParse(trimmed);
  }

  /// `16/12/2026` — falls back to the raw value when parsing fails.
  static String formatDate(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return '—';
    final DateTime? date = parseDateString(trimmed);
    if (date == null) return trimmed;
    return '${date.day}/${date.month}/${date.year}';
  }

  /// `الأربعاء، 16 ديسمبر 2026`
  static String formatLongDateAr(DateTime date) {
    return '${_weekdayNames[date.weekday]}، ${date.day} '
        '${_monthNames[date.month]} ${date.year}';
  }

  static String greetingFor(DateTime now) {
    return now.hour < 12 ? 'صباح الخير' : 'مساء الخير';
  }

  /// Weekly schedule summary for a group, e.g. `السبت (9:00 ص - 11:00 ص)`.
  static String scheduleLabel(TeacherGroup group) {
    final List<TeacherWorkingDay> active = group.activeWorkingDays;
    if (active.isEmpty) return group.legacySchedule.trim();
    return active
        .map(
          (TeacherWorkingDay day) =>
              '${dayLabel(day.day)} '
              '(${formatTimeRange(day.startTime, day.endTime)})',
        )
        .join('، ');
  }

  /// Compact notification timestamp (time today, yesterday, or date).
  static String notificationTime(DateTime? date, {DateTime? now}) {
    if (date == null) return '';
    final DateTime current = now ?? DateTime.now();
    final String dateKey = teacherDateString(date);
    if (dateKey == teacherDateString(current)) {
      return formatMinutes(date.hour * 60 + date.minute);
    }
    final String yesterdayKey = teacherDateString(
      current.subtract(const Duration(days: 1)),
    );
    if (dateKey == yesterdayKey) return 'أمس';
    return '${date.day}/${date.month}/${date.year}';
  }
}
