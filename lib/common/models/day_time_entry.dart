import 'package:flutter/material.dart';

class DayTimeEntry {
  final DateTime date;
  TimeOfDay time;
  DayTimeEntry(this.date, {TimeOfDay? time}) : time = time ?? defaultTime(date, DateTime.now());

  static TimeOfDay defaultTime(DateTime date, DateTime now) {
    return DateUtils.isSameDay(date, now) ? TimeOfDay.fromDateTime(now) : const TimeOfDay(hour: 9, minute: 0);
  }
}

// SUMMARY
// A calendar date paired with the time of day an order or booking repeats on, with the default time for a new date.
