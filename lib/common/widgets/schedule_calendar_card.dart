import 'package:flutter/material.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

List<DateTime> calendarDays(DateTime month) {
  final leadingCount = (month.weekday - 1) % 7;
  final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
  final days = <DateTime>[];
  for (int i = leadingCount; i > 0; i--) {
    days.add(DateTime(month.year, month.month, 1 - i));
  }
  for (int i = 1; i <= daysInMonth; i++) {
    days.add(DateTime(month.year, month.month, i));
  }
  final trailing = (7 - days.length % 7) % 7;
  for (int i = 1; i <= trailing; i++) {
    days.add(DateTime(month.year, month.month + 1, i));
  }
  return days;
}

(DateTime?, DateTime?) nextRange(DateTime tapped, DateTime? start, DateTime? end) {
  if (start == null || end != null) return (tapped, null);
  return tapped.isBefore(start) ? (tapped, null) : (start, tapped);
}

class RepeatRangeCalendar extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final void Function(DateTime? start, DateTime? end) onChanged;
  const RepeatRangeCalendar({super.key, required this.startDate, required this.endDate, required this.onChanged});

  @override
  State<RepeatRangeCalendar> createState() => _RepeatRangeCalendarState();
}

class _RepeatRangeCalendarState extends State<RepeatRangeCalendar> {
  late DateTime _month = DateTime((widget.startDate ?? DateTime.now()).year, (widget.startDate ?? DateTime.now()).month);

  @override
  Widget build(BuildContext context) {
    return CalendarCard(
      monthLabel: DateConverter.formatMonthYear(_month),
      days: calendarDays(_month),
      displayedMonth: _month,
      selectedDate: DateTime.now(),
      startDate: widget.startDate,
      endDate: widget.endDate,
      isRangeMode: true,
      onPrevMonth: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
      onNextMonth: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
      onDateSelected: (DateTime date) {
        final (DateTime? start, DateTime? end) = nextRange(date, widget.startDate, widget.endDate);
        widget.onChanged(start, end);
      },
    );
  }
}

class CalendarCard extends StatelessWidget {
  final String monthLabel;
  final List<DateTime> days;
  final DateTime displayedMonth;
  final DateTime selectedDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isRangeMode;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final void Function(DateTime) onDateSelected;

  static const _dayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  const CalendarCard({
    required this.monthLabel, required this.days, required this.displayedMonth,
    required this.selectedDate, this.startDate, this.endDate, this.isRangeMode = false,
    required this.onPrevMonth, required this.onNextMonth, required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: onPrevMonth,
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: Icon(Icons.arrow_back_ios_rounded, size: 14, color: Theme.of(context).disabledColor),
              ),
            ),
            Text(monthLabel, style: robotoMedium),
            GestureDetector(
              onTap: onNextMonth,
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Theme.of(context).disabledColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Row(
          children: _dayHeaders.map((d) => Expanded(
            child: Center(
              child: Text(d,
                style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).disabledColor,
                ),
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        // Calendar rows
        for (int row = 0; row < days.length ~/ 7; row++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: List.generate(7, (col) {
                final date = days[row * 7 + col];
                final today = DateUtils.dateOnly(DateTime.now());
                final isPast = date.isBefore(today);
                final isDisabled = isPast;

                final bool isRangeStart = isRangeMode && startDate != null && DateUtils.isSameDay(date, startDate!);
                final bool isRangeEnd = isRangeMode && endDate != null && DateUtils.isSameDay(date, endDate!);
                final bool isInRange = isRangeMode && startDate != null && endDate != null &&
                    date.isAfter(startDate!) && date.isBefore(endDate!);
                final bool isSelected = isRangeMode ? (isRangeStart || isRangeEnd) : DateUtils.isSameDay(date, selectedDate);

                BoxDecoration? cellDecoration;
                if (isSelected) {
                  cellDecoration = BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                  );
                } else if (isInRange) {
                  cellDecoration = BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                  );
                } else if (isDisabled) {
                  cellDecoration = BoxDecoration(
                    color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                  );
                }

                return Expanded(
                  child: GestureDetector(
                    // An undecorated cell only hit-tests its digits, so taps around the number were lost.
                    behavior: HitTestBehavior.opaque,
                    onTap: isDisabled ? null : () => onDateSelected(date),
                    child: Center(
                      child: Container(
                        width: 34, height: 34,
                        alignment: Alignment.center,
                        decoration: cellDecoration,
                        child: Text(
                          '${date.day}',
                          style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected
                                ? Colors.white
                                : isDisabled ? Theme.of(context).disabledColor : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
      ]),
    );
  }
}

// SUMMARY
// Month calendar card for choosing a date or a date range, the range calendar built on it, and the helpers that
// lay out a month and extend a range. Shared by the service date picker and the pharmacy repeat schedule sheet.
