import 'package:flutter_test/flutter_test.dart';
import 'package:runway/models/recurring_date.dart';

void main() {
  group('Frequency.step', () {
    group('weekly', () {
      test('steps forward correctly', () {
        final date = DateTime(2024, 11, 15);
        final result = Period.weekly.step(date, 2);
        expect(result, DateTime(2024, 11, 29));
      });

      test('steps backward correctly', () {
        final date = DateTime(2024, 11, 15);
        final result = Period.weekly.step(date, -2);
        expect(result, DateTime(2024, 11, 1));
      });
    });

    group('biweekly', () {
      test('steps forward correctly', () {
        final date = DateTime(2024, 11, 1);
        final result = Period.biweekly.step(date, 2);
        expect(result, DateTime(2024, 11, 29)); // +28 days
      });

      test('steps backward correctly', () {
        final date = DateTime(2024, 11, 29);
        final result = Period.biweekly.step(date, -2);
        expect(result, DateTime(2024, 11, 1));
      });
    });

    group('monthly', () {
      test('steps forward correctly', () {
        final date = DateTime(2024, 11, 15);
        final result = Period.monthly.step(date, 2);
        expect(result, DateTime(2025, 1, 15));
      });

      test('steps backward correctly', () {
        final date = DateTime(2024, 3, 15);
        final result = Period.monthly.step(date, -2);
        expect(result, DateTime(2024, 1, 15));
      });

      test('handles month overflow - Jan 31 to Feb', () {
        final date = DateTime(2024, 1, 31);
        final result = Period.monthly.step(date, 1);
        expect(result, DateTime(2024, 2, 29)); // Leap year
      });

      test('handles month overflow - Jan 31 to Feb non-leap', () {
        final date = DateTime(2023, 1, 31);
        final result = Period.monthly.step(date, 1);
        expect(result, DateTime(2023, 2, 28));
      });

      test('handles month overflow backward', () {
        final date = DateTime(2024, 3, 31);
        final result = Period.monthly.step(date, -1);
        expect(result, DateTime(2024, 2, 29));
      });

      test('handles year boundary forward', () {
        final date = DateTime(2024, 11, 15);
        final result = Period.monthly.step(date, 3);
        expect(result, DateTime(2025, 2, 15));
      });

      test('handles year boundary backward', () {
        final date = DateTime(2024, 2, 15);
        final result = Period.monthly.step(date, -3);
        expect(result, DateTime(2023, 11, 15));
      });
    });

    group('yearly', () {
      test('steps forward correctly', () {
        final date = DateTime(2024, 11, 15);
        final result = Period.yearly.step(date, 2);
        expect(result, DateTime(2026, 11, 15));
      });

      test('steps backward correctly', () {
        final date = DateTime(2024, 11, 15);
        final result = Period.yearly.step(date, -2);
        expect(result, DateTime(2022, 11, 15));
      });

      test('handles leap year - Feb 29 to non-leap year', () {
        final date = DateTime(2024, 2, 29);
        final result = Period.yearly.step(date, 1);
        expect(result, DateTime(2025, 2, 28));
      });

      test('handles leap year - Feb 29 to next leap year', () {
        final date = DateTime(2024, 2, 29);
        final result = Period.yearly.step(date, 4);
        expect(result, DateTime(2028, 2, 29));
      });

      test('handles leap year backward', () {
        final date = DateTime(2024, 2, 29);
        final result = Period.yearly.step(date, -1);
        expect(result, DateTime(2023, 2, 28));
      });
    });

    group('edge cases', () {
      test('step by zero returns same date', () {
        final date = DateTime(2024, 11, 15);
        expect(Period.weekly.step(date, 0), date);
        expect(Period.monthly.step(date, 0), date);
        expect(Period.yearly.step(date, 0), date);
      });
    });
  });
}
