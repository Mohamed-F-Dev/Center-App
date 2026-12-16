import 'package:intl/intl.dart';

/// Arabic-aware formatting helpers (dates, times, currency).
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'ar_EG',
    symbol: 'ج.م',
    decimalDigits: 0,
  );

  static final DateFormat _fullDate = DateFormat.yMMMMd('ar');
  static final DateFormat _time = DateFormat.jm('ar');

  static String currency(num value) => _currency.format(value);

  static String fullDate(DateTime value) => _fullDate.format(value);

  static String time(DateTime value) => _time.format(value);
}
