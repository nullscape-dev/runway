import 'package:runway/models/recurring_date.dart';

extension DateTimeExt on DateTime {
  /// Strips the time parameters from the date.
  DateTime getDate() {
    return DateTime(year, month, day);
  }

  /// Gets whether this date is the same as the other.
  bool isDate(DateTime other) {
    return other.year == year && other.month == month && other.day == day;
  }

  /// Gets whether this date is before of the same as other.
  bool isBeforeOrSame(DateTime other) {
    return isBefore(other) || isDate(other);
  }

  /// Gets whether this dates is between start (inclusive) or end (exclusive).
  bool isBetween(DateTime start, DateTime end) {
    return (isAfter(start) || isDate(start)) && isBefore(end);
  }

  DateTime step(Period freq, int count) {
    return freq.step(this, count);
  }

  DateTime tomorrow() {
    return Period.daily.step(this, 1);
  }

  DateTime yesterday() {
    return Period.daily.step(this, -1);
  }

  /// Gets a DateTime object for today without the time.
  static DateTime today() {
    return DateTime.now().getDate();
  }
}
