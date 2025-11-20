import 'package:flutter_test/flutter_test.dart';
import 'package:runway/models/recurring_date.dart';

void main() {
  group('RecurringDate - Inclusive/Exclusive behavior', () {
    test('findBeforeOrSame when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15)); // Returns the occurrence itself
    });

    test('findBefore when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 15));
      expect(
        result,
        DateTime(2024, 11, 8),
      ); // Skips the occurrence, goes to previous
    });

    test('findAfterOrSame when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15)); // Returns the occurrence itself
    });

    test('findAfter when date matches occurrence', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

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
        ..frequency = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findBefore finds occurrence before date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findAfterOrSame finds occurrence after date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 22));
    });

    test('findAfter finds occurrence after date', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

      final result = recurring.findAfter(DateTime(2024, 11, 16));
      expect(result, DateTime(2024, 11, 22));
    });
  });

  group('RecurringDate - Backward search', () {
    test('findBeforeOrSame when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 1));
    });

    test('findBefore when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 1));
    });

    test('findAfterOrSame when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 8));
    });

    test('findAfter when date before origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findAfter(DateTime(2024, 11, 5));
      expect(result, DateTime(2024, 11, 8));
    });
  });

  group('RecurringDate - Origin edge cases', () {
    test('findBeforeOrSame when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findBefore when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findBefore(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 8));
    });

    test('findAfterOrSame when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findAfterOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15));
    });

    test('findAfter when date equals origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 15)
        ..frequency = Period.weekly;

      final result = recurring.findAfter(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 22));
    });
  });

  group('RecurringDate - Distant dates', () {
    test('handles distant past origin', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2020, 1, 1)
        ..frequency = Period.weekly;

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
        ..frequency = Period.weekly;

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
        ..frequency = Period.weekly;

      // date has time component
      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15, 14, 30));
      // Should match date without time
      expect(result, DateTime(2024, 11, 15));
    });

    test('strips time from origin', () {
      final recurring = RecurringDate()
        ..origin =
            DateTime(2024, 11, 1, 10, 0) // Origin has time
        ..frequency = Period.weekly;

      final result = recurring.findBeforeOrSame(DateTime(2024, 11, 15));
      expect(result, DateTime(2024, 11, 15)); // Time should be stripped
    });
  });

  group('RecurringDate - Consistency checks', () {
    test('findBefore always returns date before findBeforeOrSame', () {
      final recurring = RecurringDate()
        ..origin = DateTime(2024, 11, 1)
        ..frequency = Period.weekly;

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
        ..frequency = Period.weekly;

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
        ..frequency = Period.weekly;

      final date = DateTime(2024, 11, 15);
      final before = recurring.findBefore(date);
      final after = recurring.findAfter(date);

      expect(before.isAtSameMomentAs(after), false);
    });
  });
}
