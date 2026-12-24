import 'package:flutter_test/flutter_test.dart';
import 'package:runway/models/recurring_date.dart';

void main() {
  group('RecurringDate - Inclusive/Exclusive behavior', () {
    test('findBeforeOrSame when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15)); // Returns the occurrence itself
    });

    test('findBefore when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 15));
      expect(
        result,
        DateTime(2024, 11, 8),
      ); // Skips the occurrence, goes to previous
    });

    test('findAfterOrSame when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15)); // Returns the occurrence itself
    });

    test('findAfter when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findAfter(DateTime(2024, 11, 15));
      expect(
        result,
        DateTime(2024, 11, 22),
      ); // Skips the occurrence, goes to next
    });
  });

  group('RecurringDate - Forward search', () {
    test('findBeforeOrSame finds occurrence before date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findBefore finds occurrence before date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findAfterOrSame finds occurrence after date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 22));
    });

    test('findAfter finds occurrence after date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findAfter(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 22));
    });
  });

  group('RecurringDate - Backward search', () {
    test('findBeforeOrSame when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 1));
    });

    test('findBefore when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 1));
    });

    test('findAfterOrSame when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 8));
    });

    test('findAfter when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findAfter(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 8));
    });
  });

  group('RecurringDate - Origin edge cases', () {
    test('findBeforeOrSame when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findBefore when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 8));
    });

    test('findAfterOrSame when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findAfter when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.findAfter(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 22));
    });
  });

  group('RecurringDate - Distant dates', () {
    test('handles distant past origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2020, 1, 1)
        ..period = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 18));
      expect(result.year, 2024);
      expect(result.month, 11);
      expect(
        result.day,
        greaterThanOrEqualTo(11),
      ); // Within a week before Nov 18
      expect(result.day, lessThanOrEqualTo(18));
    });

    test('handles distant future date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2030, 6, 15));
      expect(result.year, 2030);
      expect(result.month, 6);
      expect(result.isBefore(DateTime(2030, 6, 16)), true);
    });
  });

  group('RecurringDate - Time component handling', () {
    test('strips time from date date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      // date has time component
      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15, 14, 30));
      // Should match date without time
      expect(result, DateTime(2024, 11, 15));
    });

    test('strips time from origin', () {
      final recurring = RecurringDate()
        ..origin =
            DateTime(2024, 11, 1, 10, 0) // Origin has time
        ..period = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15)); // Time should be stripped
    });
  });

  group('RecurringDate - Consistency checks', () {
    test('findBefore always returns date before findBeforeOrSame', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final date = DateTime(2024, 11, 15);
      final beforeOrSame = recurring.findBeforeOrSame(date);
      final before = recurring.findBefore(date);

      expect(
        before.isBefore(beforeOrSame) || before.isAtSameMomentAs(beforeOrSame),
        true,
      );
    });

    test('findAfter always returns date after findAfterOrSame', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final date = DateTime(2024, 11, 15);
      final afterOrSame = recurring.findAfterOrSame(date);
      final after = recurring.findAfter(date);

      expect(
        after.isAfter(afterOrSame) || after.isAtSameMomentAs(afterOrSame),
        true,
      );
    });

    test('findBefore and findAfter are never equal', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final date = DateTime(2024, 11, 15);
      final before = recurring.findBefore(date);
      final after = recurring.findAfter(date);

      expect(before.isAtSameMomentAs(after), false);
    });
  });

  group('RecurringDate - Indexing checks', () {
    test('fromIndex 0 returns origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.fromIndex(0);
      expect(result, DateTime(2024, 11, 1));
    });

    test('fromIndex 1 returns occurrence after origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.fromIndex(1);
      expect(result, DateTime(2024, 11, 8));
    });

    test('fromIndex -1 returns occurrence before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 25)
        ..period = Period.weekly;

      final result = recurring.fromIndex(-1);
      expect(result, DateTime(2024, 11, 18));
    });

    test('fromIndex returns distant occurrence after origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.fromIndex(12);
      expect(result, DateTime(2026, 3, 26));
    });

    test('fromIndex returns distant occurrence before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.fromIndex(-15);
      expect(result, DateTime(2025, 9, 18));
    });

    test('getIndex origin returns 0', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.getIndex(recurring.origin);
      expect(result, 0);
    });

    test('getIndex previous occurrence returns -1', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.getIndex(DateTime(2025, 12, 25));
      expect(result, -1);
    });

    test('getIndex next occurrence returns 1', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.getIndex(DateTime(2026, 1, 8));
      expect(result, 1);
    });

    test('getIndex returns distant index after origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.getIndex(DateTime(2026, 3, 26));
      expect(result, 12);
    });

    test('getIndex returns distant index before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.getIndex(DateTime(2025, 9, 18));
      expect(result, -15);
    });

    test('getIndex returns null on non-occurrence date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2026, 1, 1)
        ..period = Period.weekly;

      final result = recurring.getIndex(DateTime(2025, 9, 17));
      expect(result, null);
    });
  });

  group('RecurringDate - Occurrences between', () {
    test('includes start and excludes end occurrences', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..period = Period.weekly;

      final result = recurring.between(
        DateTime(2024, 11, 8),
        DateTime(2024, 11, 22),
      );

      expect(result, [DateTime(2024, 11, 8), DateTime(2024, 11, 15)]);
    });

    test('starts at the first occurrence on or after start', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..period = Period.weekly;

      final result = recurring.between(
        DateTime(2024, 11, 2),
        DateTime(2024, 11, 16),
      );

      expect(result, [DateTime(2024, 11, 8), DateTime(2024, 11, 15)]);
    });

    test('keeps monthly occurrences anchored to the origin date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 1, 31)
        ..period = Period.monthly;

      final result = recurring.between(
        DateTime(2024, 2, 1),
        DateTime(2024, 4, 1),
      );

      expect(result, [DateTime(2024, 2, 29), DateTime(2024, 3, 31)]);
    });

    test(
      'treats boundaries as dates and returns an empty array for empty windows',
      () {
        final recurring = RecurringDate()
          ..origin = DateTime(2024, 11, 8, 10)
          ..period = Period.weekly;

        expect(
          recurring.between(DateTime(2024, 11, 8, 23), DateTime(2024, 11, 15)),
          [DateTime(2024, 11, 8)],
        );
        expect(
          recurring.between(DateTime(2024, 11, 8), DateTime(2024, 11, 8, 23)),
          [],
        );
      },
    );
  });

  group('RecurringDate.count', () {
    final weekly = RecurringDate()
      ..origin = DateTime(2024, 11, 1)
      ..period = Period.weekly;

    test('includes the start day and excludes the exact end instant', () {
      final start = DateTime(2024, 11, 8, 12);
      final end = DateTime(2024, 11, 15);

      expect(weekly.count(start, end), 1);
      expect(weekly.count(start, end.add(const Duration(microseconds: 1))), 2);
    });

    test('returns zero for empty, reversed, and occurrence-free windows', () {
      final start = DateTime(2024, 11, 8);
      final end = DateTime(2024, 11, 15);

      expect(weekly.count(start, start), 0);
      expect(weekly.count(end, start), 0);
      expect(weekly.count(DateTime(2024, 11, 9), end), 0);
    });

    test(
      'counts every other week across the origin with off-schedule bounds',
      () {
        final recurring = RecurringDate()
          ..origin = DateTime(2024, 1, 15)
          ..period = Period.weekly
          ..stride = 2;

        // January 1, 15, and 29.
        expect(
          recurring.count(DateTime(2023, 12, 31), DateTime(2024, 2, 1)),
          3,
        );
      },
    );

    test('counts leap day and returns to the 31st in March', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 1, 31)
        ..period = Period.monthly;
      final start = DateTime(2024, 2, 29);

      expect(recurring.count(start, DateTime(2024, 3, 31)), 1);
      expect(recurring.count(start, DateTime(2024, 4, 1)), 2);
    });
  });

  group('RecurringDate - Interval support', () {
    test('null interval defaults to the existing every-period behavior', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 1, 1)
        ..period = Period.weekly;

      expect(recurring.interval, 1);
      expect(recurring.fromIndex(1), DateTime(2024, 1, 8));
    });

    test('zero and negative intervals behave as one', () {
      for (final interval in <int?>[0, -1]) {
        final recurring = RecurringDate()
          ..origin = DateTime(2024, 1, 1)
          ..period = Period.weekly
          ..stride = interval;

        expect(recurring.interval, 1);
        expect(recurring.fromIndex(1), DateTime(2024, 1, 8));
      }
    });

    test('interval 2 searches and indexes every other weekly period', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 1, 1)
        ..period = Period.weekly
        ..stride = 2;

      expect(recurring.fromIndex(1), DateTime(2024, 1, 15));
      expect(recurring.fromIndex(-1), DateTime(2023, 12, 18));
      expect(
        recurring.findBeforeOrSame(DateTime(2024, 1, 8)),
        DateTime(2024, 1, 1),
      );
      expect(recurring.findBefore(DateTime(2024, 1, 15)), DateTime(2024, 1, 1));
      expect(
        recurring.findAfterOrSame(DateTime(2024, 1, 8)),
        DateTime(2024, 1, 15),
      );
      expect(recurring.findAfter(DateTime(2024, 1, 15)), DateTime(2024, 1, 29));
      expect(recurring.getIndex(DateTime(2024, 1, 8)), isNull);
      expect(recurring.getIndex(DateTime(2024, 1, 15)), 1);
      expect(recurring.getIndex(DateTime(2023, 12, 18)), -1);
    });

    test('interval 6 advances six base periods for each occurrence index', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 1, 1)
        ..period = Period.weekly
        ..stride = 6;

      expect(recurring.fromIndex(1), DateTime(2024, 2, 12));
      expect(recurring.fromIndex(-1), DateTime(2023, 11, 20));
      expect(
        recurring.findAfterOrSame(DateTime(2024, 1, 2)),
        DateTime(2024, 2, 12),
      );
      expect(recurring.findBefore(DateTime(2024, 2, 12)), DateTime(2024, 1, 1));
      expect(recurring.findAfter(DateTime(2024, 2, 12)), DateTime(2024, 3, 25));
    });

    test('interval preserves anchored month-end dates', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 1, 31)
        ..period = Period.monthly
        ..stride = 2;

      expect(
        recurring.findAfterOrSame(DateTime(2024, 2, 1)),
        DateTime(2024, 3, 31),
      );
      expect(recurring.fromIndex(2), DateTime(2024, 5, 31));
      expect(recurring.getIndex(DateTime(2024, 2, 29)), isNull);
      expect(recurring.getIndex(DateTime(2024, 3, 31)), 1);
    });

    test('between uses logical occurrence indexes and a half-open window', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 1, 1)
        ..period = Period.weekly
        ..stride = 2;

      expect(recurring.between(DateTime(2024, 1, 8), DateTime(2024, 1, 29)), [
        DateTime(2024, 1, 15),
      ]);
    });
  });
}
