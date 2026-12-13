import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/common/models/day_time_entry.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 1, 16, 56);

  test('another day defaults to 9:00', () {
    expect(DayTimeEntry.defaultTime(DateTime(2026, 11, 2), now), const TimeOfDay(hour: 9, minute: 0));
  });

  test('today defaults to the current time', () {
    expect(DayTimeEntry.defaultTime(DateTime(2026, 11, 1), now), const TimeOfDay(hour: 16, minute: 56));
  });
}

// SUMMARY
// Checks a picked day's default time, which is the current time when that day is today.
