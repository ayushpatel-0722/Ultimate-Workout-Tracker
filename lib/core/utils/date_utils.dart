import 'package:intl/intl.dart';

/// Date formatting and weekday helpers for workouts and routines.
abstract final class AppDateUtils {
  static final DateFormat _dayMonthYear = DateFormat('d MMM yyyy');
  static final DateFormat _shortDate = DateFormat('EEE, d MMM');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _time24 = DateFormat('HH:mm');

  static String formatFullDate(DateTime date) => _dayMonthYear.format(date);

  static String formatShortDate(DateTime date) => _shortDate.format(date);

  static String toIsoDate(DateTime date) => _isoDate.format(date);

  static String formatTime(DateTime date) => _time24.format(date);

  /// Returns 1 (Monday) through 7 (Sunday) matching [DateTime.weekday].
  static int todayWeekday() => DateTime.now().weekday;

  static String weekdayName(int weekday) {
    return switch (weekday) {
      1 => 'Monday',
      2 => 'Tuesday',
      3 => 'Wednesday',
      4 => 'Thursday',
      5 => 'Friday',
      6 => 'Saturday',
      7 => 'Sunday',
      _ => throw ArgumentError.value(weekday, 'weekday', 'Must be 1..7'),
    };
  }

  static String weekdayShort(int weekday) =>
      weekdayName(weekday).substring(0, 3);

  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }
}
