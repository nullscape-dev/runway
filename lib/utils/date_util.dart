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

  /// Adds weeks to the date.
  static DateTime addWeeks(DateTime date, int weeks) {
    return date.add(Duration(days: weeks * 7));
  }

  /// Adds months to a date and returns the
  /// last day of the previous month if overflown.
  static DateTime addMonths(DateTime date, int months) {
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
  static DateTime addYears(DateTime date, int years) {
    DateTime result = DateTime(date.year + years, date.month, date.day);

    // Handle leap-year overflow
    if (result.month != date.month) {
      result = DateTime(result.year, result.month, 0);
    }

    return result;
  }

  /// Gets the previous occurance of a date from the target.
  static DateTime findPreviousDate(
    DateTime target,
    DateTime start,
    Frequency freq,
  ) {
    switch (freq) {
      case Frequency.daily:
        return _findPreviousDate(
          target,
          start,
          (target, count) => target.add(Duration(days: count)),
        );
      case Frequency.weekly:
        return _findPreviousDate(target, start, addWeeks);
      case Frequency.monthly:
        return _findPreviousDate(target, start, addMonths);
      case Frequency.yearly:
        return _findPreviousDate(target, start, addYears);
    }
  }

  static DateTime _findPreviousDate(
    DateTime target,
    DateTime start,
    DateTime Function(DateTime, int) addSteps,
  ) {
    target = strip(target);
    start = strip(start);

    DateTime candidate = start;
    int steps = 0;
    int direction = candidate.isBefore(target) ? 1 : -1;

    while (true) {
      steps += direction;
      DateTime next = addSteps(start, steps);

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
    return getNextDateFromPrevious(findPreviousDate(target, start, freq), freq);
  }

  /// Gets the nexts date from the previous date.
  static DateTime getNextDateFromPrevious(DateTime previous, Frequency freq) {
    switch (freq) {
      case Frequency.daily:
        return previous.add(Duration(days: 1));
      case Frequency.weekly:
        return addWeeks(previous, 1);
      case Frequency.monthly:
        return addMonths(previous, 1);
      case Frequency.yearly:
        return addYears(previous, 1);
    }
  }
}

enum Frequency { daily, weekly, monthly, yearly }
