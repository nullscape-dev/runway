import 'package:isar_community/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';

part 'recurring_date.g.dart';

@embedded
class RecurringDate {
  late DateTime origin;
  @enumerated
  late Period period;
  int? stride;

  @ignore
  int get interval => stride != null && stride! > 0 ? stride! : 1;

  @ignore
  double get averageDays => period.days * interval;

  ({DateTime date, int index}) _find(
    DateTime date,
    bool before,
    bool inclusive,
  ) {
    final origin = this.origin.getDate();
    date = date.getDate();
    if (!inclusive) {
      date = Period.daily.step(date, before ? -1 : 1);
    }

    final interval = this.interval;
    var steps = switch (period) {
      Period.daily => _floorDivide(_daysBetween(origin, date), interval),
      Period.weekly => _floorDivide(_daysBetween(origin, date), 7 * interval),
      Period.biweekly => _floorDivide(
        _daysBetween(origin, date),
        14 * interval,
      ),
      Period.monthly => _floorDivide(
        (date.year - origin.year) * 12 + date.month - origin.month,
        interval,
      ),
      Period.yearly => _floorDivide(date.year - origin.year, interval),
    };

    var candidate = period.step(origin, steps * interval);
    if (candidate.isAfter(date) && before) {
      steps--;
      candidate = period.step(origin, steps * interval);
    } else if (candidate.isBefore(date) && !before) {
      steps++;
      candidate = period.step(origin, steps * interval);
    }
    return (date: candidate, index: steps);
  }

  static int _daysBetween(DateTime start, DateTime end) {
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    final endUtc = DateTime.utc(end.year, end.month, end.day);
    return endUtc.difference(startUtc).inDays;
  }

  static int _floorDivide(int value, int divisor) {
    final quotient = value ~/ divisor;
    return value < 0 && value % divisor != 0 ? quotient - 1 : quotient;
  }

  /// Finds the occurrence exclusively before [date].
  DateTime findBefore(DateTime date) => _find(date, true, false).date;

  /// Finds the occurrence inclusively before [date].
  DateTime findBeforeOrSame(DateTime date) => _find(date, true, true).date;

  /// Finds the occurrence exclusively after [date].
  DateTime findAfter(DateTime date) => _find(date, false, false).date;

  /// Finds the occurrence inclusively after [date].
  DateTime findAfterOrSame(DateTime date) => _find(date, false, true).date;

  /// Returns an occurrence from [index].
  DateTime fromIndex(int index) {
    return period.step(origin, index * interval);
  }

  /// Counts occurrences from the day of [start] up to the instant [end] exclusive.
  int count(DateTime start, DateTime end) {
    final first = _find(start, false, true);
    if (!first.date.isBefore(end)) return 0;

    final last = _find(end.toLocal(), true, true);
    // An occurrence at midnight counts only if the window extends past it.
    return last.index - first.index + (last.date.isBefore(end) ? 1 : 0);
  }

  /// Returns occurrences in the date window [start, end) as date-only values.
  List<DateTime> between(DateTime start, DateTime end) {
    final startDate = start.getDate();
    final endDate = end.getDate();
    if (!startDate.isBefore(endDate)) return [];

    final originDate = origin.getDate();
    var occurrence = findAfterOrSame(startDate);
    var occurrenceIndex = getIndex(occurrence)!;
    final occurrences = <DateTime>[];

    while (occurrence.isBefore(endDate)) {
      occurrences.add(occurrence);
      occurrenceIndex++;
      occurrence = period.step(originDate, occurrenceIndex * interval);
    }

    return occurrences;
  }

  /// Finds the occurrence index from [date] or null if it's not an occurrence.
  int? getIndex(DateTime date) {
    final result = _find(date, true, true);
    if (result.date.isDate(date)) {
      return result.index;
    } else {
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'origin': origin.toIso8601String(),
      'period': period.name,
      'stride': stride,
    };
  }

  static RecurringDate fromJson(Map<String, dynamic> json) {
    return RecurringDate()
      ..origin = DateTime.parse(json['origin'])
      ..period = Period.values.firstWhere((e) => e.name == json['period'])
      ..stride = json['stride'] as int?;
  }
}

enum Period {
  daily(days: 1),
  weekly(days: 7),
  biweekly(days: 14),
  monthly(days: 30.44),
  yearly(days: 365);

  final double days;
  const Period({required this.days});

  /// Steps `count` number of times.
  DateTime step(DateTime date, int count) {
    if (count == 0) return date;

    switch (this) {
      case Period.daily:
        return _addDays(date, count);
      case Period.weekly:
        return _addDays(date, count * 7);
      case Period.biweekly:
        return _addDays(date, count * 14);
      case Period.monthly:
        return _addMonths(date, count);
      case Period.yearly:
        return _addYears(date, count);
    }
  }

  /// Steps once.
  DateTime once(DateTime date) => step(date, 1);

  /// Adds days to a date.
  static DateTime _addDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }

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
