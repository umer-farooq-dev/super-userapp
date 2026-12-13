import 'package:flutter/material.dart';

enum BookingRepeatType { daily, weekly, custom }

class MultipleBookingTypeSection extends StatefulWidget {
  final VoidCallback? onSwitchToSingleBooking;
  const MultipleBookingTypeSection({super.key, this.onSwitchToSingleBooking});

  static const dayKeys = [
    'saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday',
  ];

  // Dart weekday: Mon=1 … Sun=7 — maps to our index: Sat=0,Sun=1,Mon=2,Tue=3,Wed=4,Thu=5,Fri=6
  static const dartWeekdayToIndex = {1: 2, 2: 3, 3: 4, 4: 5, 5: 6, 6: 0, 7: 1};

  static int weeklyOccurrences(DateTimeRange range, Set<int> days) {
    int count = 0;
    var d = range.start;
    while (!d.isAfter(range.end)) {
      if (days.contains(dartWeekdayToIndex[d.weekday])) count++;
      d = d.add(const Duration(days: 1));
    }
    return count;
  }

  @override
  State<MultipleBookingTypeSection> createState() => _MultipleBookingTypeSectionState();
}

class _MultipleBookingTypeSectionState extends State<MultipleBookingTypeSection> {
  @override
  Widget build(BuildContext context) {
    return const SizedBox();
  }
}
