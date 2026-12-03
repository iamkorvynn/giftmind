import 'package:intl/intl.dart';

/// Calendar-day and UTC/local date helpers for GiftMind.
class DateTimeUtils {
  DateTimeUtils._();

  static final DateFormat _fullDateFormat = DateFormat.yMMMd();
  static final DateFormat _monthDayFormat = DateFormat.MMMd();
  static final DateFormat _monthYearFormat = DateFormat.yMMM();

  /// Converts a local calendar date into UTC epoch milliseconds at local noon
  /// so midnight DST transitions cannot shift the calendar day.
  static int utcMillisFromLocalDate(DateTime localDate) {
    final normalized = DateTime(localDate.year, localDate.month, localDate.day, 12);
    return normalized.toUtc().millisecondsSinceEpoch;
  }

  /// Converts UTC epoch milliseconds into a local date-only [DateTime].
  static DateTime localDateFromUtcMillis(int utcMillis) {
    final local = DateTime.fromMillisecondsSinceEpoch(utcMillis, isUtc: true).toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Converts a [DateTime] into a local date-only [DateTime].
  static DateTime dateOnlyLocal(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    return DateTime(local.year, local.month, local.day);
  }

  /// Current UTC epoch milliseconds.
  static int nowUtcMillis() => DateTime.now().toUtc().millisecondsSinceEpoch;

  /// Returns true if [year] is a Gregorian leap year.
  static bool isLeapYear(int year) {
    if (year % 400 == 0) return true;
    if (year % 100 == 0) return false;
    return year % 4 == 0;
  }

  /// Returns the number of calendar days in [month] of [year].
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Resolves a recurring month/day in [targetYear], falling back from Feb 29
  /// to Feb 28 in non-leap years.
  static DateTime resolveYearlyDate(int targetYear, int month, int day) {
    final resolvedDay = (month == 2 && day == 29 && !isLeapYear(targetYear)) ? 28 : day;
    final maxDay = daysInMonth(targetYear, month);
    final clampedDay = resolvedDay > maxDay ? maxDay : resolvedDay;
    return DateTime(targetYear, month, clampedDay);
  }

  /// Computes the next yearly occurrence on or after [referenceLocal]'s
  /// calendar day.
  static DateTime nextYearlyOccurrence(
    DateTime originalLocal, {
    DateTime? referenceLocal,
  }) {
    final today = dateOnlyLocal(referenceLocal ?? DateTime.now());
    final candidateThisYear = resolveYearlyDate(
      today.year,
      originalLocal.month,
      originalLocal.day,
    );
    if (!candidateThisYear.isBefore(today)) {
      return candidateThisYear;
    }
    return resolveYearlyDate(
      today.year + 1,
      originalLocal.month,
      originalLocal.day,
    );
  }

  /// Computes exact calendar-day difference between [referenceLocal] and
  /// [targetLocal], immune to DST hour shifts.
  static int daysUntil(
    DateTime targetLocal, {
    DateTime? referenceLocal,
  }) {
    final today = dateOnlyLocal(referenceLocal ?? DateTime.now());
    final target = dateOnlyLocal(targetLocal);
    final utcToday = DateTime.utc(today.year, today.month, today.day);
    final utcTarget = DateTime.utc(target.year, target.month, target.day);
    return utcTarget.difference(utcToday).inDays;
  }

  /// Computes the age a person turns on [occurrenceLocal] given [birthLocal].
  static int turningAge(DateTime birthLocal, DateTime occurrenceLocal) {
    final age = occurrenceLocal.year - birthLocal.year;
    return age < 0 ? 0 : age;
  }

  /// Formats UTC epoch milliseconds as a localized full date (e.g. "Dec 3, 2026").
  static String formatFullDateFromMillis(int utcMillis) {
    return _fullDateFormat.format(localDateFromUtcMillis(utcMillis));
  }

  /// Formats a local [DateTime] as a localized full date (e.g. "Dec 3, 2026").
  static String formatFullDate(DateTime localDate) {
    return _fullDateFormat.format(dateOnlyLocal(localDate));
  }

  /// Formats a local [DateTime] as short month & day (e.g. "Dec 3").
  static String formatMonthDay(DateTime localDate) {
    return _monthDayFormat.format(dateOnlyLocal(localDate));
  }

  /// Formats a calendar month and year (e.g. "Dec 2026").
  static String formatMonthYear(int year, int month) {
    return _monthYearFormat.format(DateTime(year, month));
  }
}
