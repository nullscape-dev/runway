sealed class DateUtil {
  /// Returns DateTime.now(), but stripped of time data.
  static DateTime today() {
    return strip(DateTime.now());
  }

  static DateTime strip(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Checks whether two dates are the same.
  static bool isSameDate(DateTime a, DateTime b) {
    return a.day == b.day && a.month == b.month && a.year == b.year;
  }

  /// Gets the previous occurance of a date from the target.
  static DateTime findPreviousDate(
    DateTime target,
    DateTime start,
    Frequency freq,
  ) {
    target = strip(target);
    start = strip(start);

    DateTime candidate = start;
    int steps = 0;
    int direction = candidate.isBefore(target) ? 1 : -1;

    while (true) {
      steps += direction;
      DateTime next = freq.step(start, steps);

      if (direction == 1) {
        // Going forward: stop when we pass target
        if (next.isAfter(target) || isSameDate(next, target)) break;
      } else {
        // Going backward: stop when we reach or pass target
        if (next.isBefore(target) || isSameDate(next, target)) {
          candidate = next;
          break;
        }
      }
      candidate = next;
    }

    return candidate;
  }

  /// Gets the next occurence from the target date.
  static DateTime findNextDate(
    DateTime target,
    DateTime start,
    Frequency freq,
  ) {
    return freq.once(findPreviousDate(target, start, freq));
  }
}

enum Frequency {
  daily,
  weekly,
  biWeekly,
  monthly,
  yearly;

  /// Steps `count` number of times.
  DateTime step(DateTime date, int count) {
    switch (this) {
      case Frequency.daily:
        return date.add(Duration(days: count));
      case Frequency.weekly:
        return date.add(Duration(days: count * 7));
      case Frequency.biWeekly:
        return date.add(Duration(days: count * 14));
      case Frequency.monthly:
        return _addMonths(date, count);
      case Frequency.yearly:
        return _addYears(date, count);
    }
  }

  /// Steps once.
  DateTime once(DateTime date) => step(date, 1);

  /// Adds months to a date and returns the
  /// last day of the previous month if overflown.
  static DateTime _addMonths(DateTime date, int months) {
    DateTime result = DateTime(date.year, date.month + months, date.day);

    // Handle month overflow
    int expectedMonth = (date.month + months - 1) % 12 + 1;
    if (expectedMonth <= 0) expectedMonth += 12;
    if (result.month != expectedMonth) {
      result = DateTime(result.year, result.month, 0);
    }

    return result;
  }

  /// Adds years to a date and returns the
  /// last day of the previous month if overflown.
  static DateTime _addYears(DateTime date, int years) {
    DateTime result = DateTime(date.year + years, date.month, date.day);

    // Handle leap-year overflow
    if (result.month != date.month) {
      result = DateTime(result.year, result.month, 0);
    }

    return result;
  }
}
