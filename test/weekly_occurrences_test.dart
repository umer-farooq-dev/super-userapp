import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/service_module/service_checkout/widgets/multiple_booking_type_section.dart';

void main() {
  // 1 Nov 2026 is a Sunday. Day indexes: Saturday 0, Sunday 1, Friday 6.
  final DateTimeRange twoWeeks = DateTimeRange(start: DateTime(2026, 11, 1), end: DateTime(2026, 11, 14));

  test('counts each chosen weekday inside the range', () {
    expect(MultipleBookingTypeSection.weeklyOccurrences(twoWeeks, {1, 6}), 4);
  });

  test('includes both ends of the range', () {
    expect(MultipleBookingTypeSection.weeklyOccurrences(twoWeeks, {0}), 2);
    expect(MultipleBookingTypeSection.weeklyOccurrences(DateTimeRange(start: DateTime(2026, 11, 1), end: DateTime(2026, 11, 1)), {1}), 1);
  });

  test('no chosen days means no orders', () {
    expect(MultipleBookingTypeSection.weeklyOccurrences(twoWeeks, {}), 0);
  });
}

// SUMMARY
// Checks how many orders a weekly repeat makes for the chosen weekdays within a date range.
