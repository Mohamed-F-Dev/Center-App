import '../../features/student/data/models/student_models.dart';

/// Arabic-aware formatting helpers for the parent/student portal, including
/// billing-month normalization compatible with the admin web app.
class StudentFormatters {
  StudentFormatters._();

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

  static const List<String> arabicMonths = <String>[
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

  static const Map<String, int> _arabicMonthsByName = <String, int>{
    'يناير': 1,
    'فبراير': 2,
    'مارس': 3,
    'أبريل': 4,
    'ابريل': 4,
    'مايو': 5,
    'يونيو': 6,
    'يوليو': 7,
    'أغسطس': 8,
    'اغسطس': 8,
    'سبتمبر': 9,
    'أكتوبر': 10,
    'اكتوبر': 10,
    'نوفمبر': 11,
    'ديسمبر': 12,
  };

  static const Map<String, int> _englishMonths = <String, int>{
    'january': 1,
    'jan': 1,
    'february': 2,
    'feb': 2,
    'march': 3,
    'mar': 3,
    'april': 4,
    'apr': 4,
    'may': 5,
    'june': 6,
    'jun': 6,
    'july': 7,
    'jul': 7,
    'august': 8,
    'aug': 8,
    'september': 9,
    'sep': 9,
    'sept': 9,
    'october': 10,
    'oct': 10,
    'november': 11,
    'nov': 11,
    'december': 12,
    'dec': 12,
  };

  static String dayLabel(String dayKey) {
    final String key = dayKey.trim().toLowerCase();
    return dayLabels[key] ?? dayKey;
  }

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

  static String dateString(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String todayString([DateTime? now]) {
    return dateString(now ?? DateTime.now());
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

  static String formatDate(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return '—';
    final DateTime? date = parseDateString(trimmed);
    if (date == null) return trimmed;
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Friendly relative label for lessons: اليوم / غداً / أمس / DD/MM/YYYY.
  static String relativeDateLabel(String value, {DateTime? now}) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return '—';
    final DateTime? date = parseDateString(trimmed);
    if (date == null) return trimmed;
    final DateTime current = now ?? DateTime.now();
    final String dateKey = dateString(date);
    if (dateKey == dateString(current)) return 'اليوم';
    if (dateKey == dateString(current.add(const Duration(days: 1)))) {
      return 'غداً';
    }
    if (dateKey == dateString(current.subtract(const Duration(days: 1)))) {
      return 'أمس';
    }
    return formatDate(trimmed);
  }

  static String formatLongDateAr(DateTime date) {
    return '${_weekdayNames[date.weekday]}، ${date.day} '
        '${arabicMonths[date.month]} ${date.year}';
  }

  static String greetingFor(DateTime now) {
    return now.hour < 12 ? 'صباح الخير' : 'مساء الخير';
  }

  static String scheduleLabel(StudentGroup group) {
    final List<StudentWorkingDay> active = group.activeWorkingDays;
    if (active.isEmpty) return group.legacySchedule.trim();
    return active
        .map(
          (StudentWorkingDay day) =>
              '${dayLabel(day.day)} '
              '(${formatTimeRange(day.startTime, day.endTime)})',
        )
        .join('، ');
  }

  // ---------------------------------------------------------------------------
  // Billing / money
  // ---------------------------------------------------------------------------

  static String _asciiDigits(String input) {
    const String arabic = '٠١٢٣٤٥٦٧٨٩';
    const String persian = '۰۱۲۳۴۵۶۷۸۹';
    final StringBuffer buffer = StringBuffer();
    for (final int rune in input.runes) {
      final String char = String.fromCharCode(rune);
      final int arabicIndex = arabic.indexOf(char);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
        continue;
      }
      final int persianIndex = persian.indexOf(char);
      if (persianIndex >= 0) {
        buffer.write(persianIndex);
        continue;
      }
      buffer.write(char);
    }
    return buffer.toString();
  }

  /// Converts any supported billing-month representation to canonical
  /// `YYYY-MM`, mirroring the admin web app's `normalizeBillingMonth`.
  static String normalizeBillingMonth(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final String text = _asciiDigits(trimmed.toLowerCase());

    final RegExpMatch? yearMatch = RegExp(r'\b(20\d\d)\b').firstMatch(text);
    final int? year = yearMatch == null
        ? null
        : int.tryParse(yearMatch.group(1)!);

    int? month;
    for (final MapEntry<String, int> entry in _arabicMonthsByName.entries) {
      if (text.contains(entry.key)) {
        month = entry.value;
        break;
      }
    }
    if (month == null) {
      for (final MapEntry<String, int> entry in _englishMonths.entries) {
        if (RegExp('\\b${entry.key}\\b').hasMatch(text)) {
          month = entry.value;
          break;
        }
      }
    }

    if (year == null || month == null) {
      final RegExpMatch? yearFirst = RegExp(r'\b(20\d\d)[-/.](\d{1,2})\b')
          .firstMatch(text);
      if (yearFirst != null) {
        final int parsedYear = int.parse(yearFirst.group(1)!);
        final int parsedMonth = int.parse(yearFirst.group(2)!);
        if (parsedMonth >= 1 && parsedMonth <= 12) {
          return '$parsedYear-${parsedMonth.toString().padLeft(2, '0')}';
        }
      }
      final RegExpMatch? monthFirst = RegExp(r'\b(\d{1,2})[-/.](20\d\d)\b')
          .firstMatch(text);
      if (monthFirst != null) {
        final int parsedMonth = int.parse(monthFirst.group(1)!);
        final int parsedYear = int.parse(monthFirst.group(2)!);
        if (parsedMonth >= 1 && parsedMonth <= 12) {
          return '$parsedYear-${parsedMonth.toString().padLeft(2, '0')}';
        }
      }
      return text.replaceAll(RegExp(r'\s+'), ' ');
    }

    return '$year-${month.toString().padLeft(2, '0')}';
  }

  static String monthKeyFor(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  /// `ديسمبر 2026`
  static String monthLabel(DateTime date) {
    return '${arabicMonths[date.month]} ${date.year}';
  }

  /// Human-friendly label for a stored payment month value.
  static String displayBillingMonth(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) return '—';
    final RegExpMatch? ymd = RegExp(r'^(\d{4})-(\d{1,2})$')
        .firstMatch(_asciiDigits(trimmed));
    if (ymd != null) {
      final int year = int.parse(ymd.group(1)!);
      final int month = int.parse(ymd.group(2)!);
      if (month >= 1 && month <= 12) return '${arabicMonths[month]} $year';
    }
    return trimmed;
  }

  /// `1,250 ج.م`
  static String formatCurrency(num value) {
    final int rounded = value.round();
    final String digits = rounded.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i += 1) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final String sign = rounded < 0 ? '-' : '';
    return '$sign$buffer ج.م';
  }

  static String formatAmount(num value) {
    final int rounded = value.round();
    final String digits = rounded.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i += 1) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final String sign = rounded < 0 ? '-' : '';
    return '$sign$buffer';
  }
}
