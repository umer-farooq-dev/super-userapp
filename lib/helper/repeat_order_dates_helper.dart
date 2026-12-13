import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RepeatOrderDatesHelper {
  static const dayKeys = [
    'saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday',
  ];

  // Dart weekday: Mon=1 … Sun=7 — maps to our index: Sat=0,Sun=1,Mon=2,Tue=3,Wed=4,Thu=5,Fri=6
  static const dartWeekdayToIndex = {1: 2, 2: 3, 3: 4, 4: 5, 5: 6, 6: 0, 7: 1};

  static DateTime _at(DateTime day, DateTime time) => DateTime(day.year, day.month, day.day, time.hour, time.minute);

  // Without a range, the selected days fall in the coming week.
  static List<DateTime> weekly(Set<int> days, DateTimeRange? range, DateTime time, DateTime now) {
    final DateTime start = DateUtils.dateOnly(range?.start ?? now);
    final DateTime end = DateUtils.dateOnly(range?.end ?? now.add(const Duration(days: 6)));
    final List<DateTime> dates = [];
    for(DateTime day = start; !day.isAfter(end); day = DateTime(day.year, day.month, day.day + 1)) {
      final DateTime date = _at(day, time);
      if(days.contains(dartWeekdayToIndex[day.weekday]) && date.isAfter(now)) {
        dates.add(date);
      }
    }
    return dates;
  }

  // Months are 1 to 12. A missing day uses the month's last day, and a date already past moves to next year.
  static List<DateTime> monthly(Set<int> months, int day, DateTime time, DateTime now) {
    DateTime dateIn(int year, int month) => _at(DateTime(year, month, day.clamp(1, DateUtils.getDaysInMonth(year, month))), time);
    return months.map((int month) {
      final DateTime thisYear = dateIn(now.year, month);
      return thisYear.isAfter(now) ? thisYear : dateIn(now.year + 1, month);
    }).toList()..sort();
  }

  // The minute keeps the date in the future by the time the server, which refuses past dates, checks it.
  static List<DateTime> moveTodaysPastTimesAhead(List<DateTime> dates, DateTime now) {
    final DateTime earliest = now.add(const Duration(minutes: 1));
    return dates.map((DateTime date) => DateUtils.isSameDay(date, now) && date.isBefore(earliest) ? earliest : date).toList();
  }

  static List<String> toApiFormat(List<DateTime> dates) => dates.map(DateFormat('yyyy-MM-dd HH:mm:ss').format).toList();
}

// SUMMARY
// Holds the weekday names and their index order for repeat schedules. Works out the delivery dates of a weekly or monthly repeat order from the customer's choices, keeps only future
// dates, moves a custom date's past time today to one minute after placing, and formats them for the order API.
