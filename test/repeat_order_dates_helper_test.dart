import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/helper/repeat_order_dates_helper.dart';

void main() {
  // 1 Nov 2026 is a Sunday. Day indexes: Saturday 0, Sunday 1, Monday 2.
  final DateTime now = DateTime(2026, 11, 1, 15, 30);
  final DateTime sixPm = DateTime(2026, 1, 1, 18);
  final DateTime noon = DateTime(2026, 1, 1, 12);

  group('weekly', () {
    test('without a range, uses the coming week', () {
      expect(RepeatOrderDatesHelper.weekly({1, 2}, null, sixPm, now), [DateTime(2026, 11, 1, 18), DateTime(2026, 11, 2, 18)]);
    });

    test('drops a time already past today', () {
      expect(RepeatOrderDatesHelper.weekly({1}, null, noon, now), isEmpty);
    });

    test('with a range, repeats each chosen day inside it', () {
      final DateTimeRange range = DateTimeRange(start: DateTime(2026, 11, 2), end: DateTime(2026, 11, 16));
      expect(RepeatOrderDatesHelper.weekly({2}, range, sixPm, now), [DateTime(2026, 11, 2, 18), DateTime(2026, 11, 9, 18), DateTime(2026, 11, 16, 18)]);
    });
  });

  group('monthly', () {
    test('a missing day uses the last day of that month', () {
      expect(RepeatOrderDatesHelper.monthly({11}, 31, sixPm, now), [DateTime(2026, 11, 30, 18)]);
      expect(RepeatOrderDatesHelper.monthly({2}, 31, sixPm, now), [DateTime(2027, 2, 28, 18)]);
    });

    test('a past date moves to next year, and dates come out in order', () {
      expect(RepeatOrderDatesHelper.monthly({1, 12}, 15, sixPm, now), [DateTime(2026, 12, 15, 18), DateTime(2027, 1, 15, 18)]);
      expect(RepeatOrderDatesHelper.monthly({11}, 1, noon, now), [DateTime(2027, 11, 1, 12)]);
    });
  });

  test('a past time today moves one minute past placing, and other dates stay', () {
    final DateTime later = DateTime(2026, 11, 1, 18);
    final DateTime tomorrow = DateTime(2026, 11, 2, 9);
    expect(RepeatOrderDatesHelper.moveTodaysPastTimesAhead([DateTime(2026, 11, 1, 9), later, tomorrow], now), [DateTime(2026, 11, 1, 15, 31), later, tomorrow]);
  });

  test('formats dates the way the API expects', () {
    expect(RepeatOrderDatesHelper.toApiFormat([DateTime(2026, 11, 5, 12)]), ['2026-11-05 12:00:00']);
  });
}

// SUMMARY
// Checks the delivery dates worked out for repeat orders, a past time today moving one minute past placing, and the format sent to the API.
