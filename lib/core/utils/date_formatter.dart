import 'package:intl/intl.dart';

/// Nederlandse datum-/tijdformattering.
abstract final class DateFormatter {
  static final DateFormat _date = DateFormat('EEEE d MMMM', 'nl_NL');
  static final DateFormat _dateShort = DateFormat('d MMM yyyy', 'nl_NL');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy HH:mm', 'nl_NL');

  static String day(DateTime d) => _capitalize(_date.format(d));
  static String shortDate(DateTime d) => _dateShort.format(d);
  static String dateTime(DateTime d) => _dateTime.format(d);

  static bool isFuture(DateTime d) => d.isAfter(DateTime.now());

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
