import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/day_time_entry.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class CustomDatesPicker extends StatefulWidget {
  final List<DayTimeEntry> initialEntries;
  final ValueChanged<List<DayTimeEntry>> onChanged;
  // Set for a caller that shows the calendar straight away under this heading, with no repeat checkbox.
  final String? calendarTitle;
  final String? calendarSubtitle;
  final String? timesTitle;
  final String? timesSubtitle;
  const CustomDatesPicker({super.key, this.initialEntries = const [], required this.onChanged,
    this.calendarTitle, this.calendarSubtitle, this.timesTitle, this.timesSubtitle,
  });

  @override
  State<CustomDatesPicker> createState() => _CustomDatesPickerState();
}

class _CustomDatesPickerState extends State<CustomDatesPicker> {
  bool _repeatEveryWeek = false;
  Set<DateTime> _selectedDates = {};
  late DateTime _displayedMonth;
  List<DayTimeEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialEntries.isNotEmpty) {
      _entries = List.of(widget.initialEntries);
      _repeatEveryWeek = true;
      _selectedDates = {for (final e in widget.initialEntries) DateUtils.dateOnly(e.date)};
      _displayedMonth = DateTime(widget.initialEntries.first.date.year, widget.initialEntries.first.date.month);
    } else {
      final now = DateTime.now();
      _displayedMonth = DateTime(now.year, now.month);
    }
  }

  void _prevMonth() => setState(() => _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1));

  void _nextMonth() => setState(() => _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1));

  void _updateEntries(VoidCallback change) {
    setState(change);
    widget.onChanged(List.of(_entries));
  }

  List<DateTime> _buildCalendarDays() {
    final leadingCount = (_displayedMonth.weekday - 1) % 7;
    final daysInMonth = DateUtils.getDaysInMonth(_displayedMonth.year, _displayedMonth.month);
    final days = <DateTime>[];
    for (int i = leadingCount; i > 0; i--) {
      days.add(DateTime(_displayedMonth.year, _displayedMonth.month, 1 - i));
    }
    for (int i = 1; i <= daysInMonth; i++) {
      days.add(DateTime(_displayedMonth.year, _displayedMonth.month, i));
    }
    final trailing = (7 - days.length % 7) % 7;
    for (int i = 1; i <= trailing; i++) {
      days.add(DateTime(_displayedMonth.year, _displayedMonth.month + 1, i));
    }
    return days;
  }

  void _onDateTapped(DateTime date) {
    final DateTime day = DateUtils.dateOnly(date);
    _updateEntries(() {
      if (_selectedDates.contains(day)) {
        _selectedDates.remove(day);
      } else {
        _selectedDates.add(day);
      }
      _rebuildEntries();
    });
  }

  void _rebuildEntries() {
    final existing = {for (var e in _entries) e.date.millisecondsSinceEpoch: e.time};
    final List<DateTime> sortedDates = _selectedDates.toList()..sort();
    _entries = sortedDates.map((d) => DayTimeEntry(d, time: existing[d.millisecondsSinceEpoch])).toList();
  }

  Future<void> _editEntryTime(int index) async {
    final entry = _entries[index];
    final picked = await showTimePicker(context: context, initialTime: entry.time);
    if (picked != null) {
      _updateEntries(() => _entries[index] = DayTimeEntry(entry.date, time: picked));
    }
  }

  void _removeEntry(int index) => _updateEntries(() {
    _selectedDates.remove(DateUtils.dateOnly(_entries[index].date));
    _entries.removeAt(index);
  });

  void _onRepeatChanged(bool v) {
    _updateEntries(() {
      _repeatEveryWeek = v;
      if (!v) {
        _selectedDates = {};
        _entries = [];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widget.calendarTitle != null ? _TitledCalendarCard(
          title: widget.calendarTitle!,
          subtitle: widget.calendarSubtitle ?? '',
          calendar: _calendarGrid(hasPastPills: true),
        ) : _RepeatCalendarCard(
          repeatEveryWeek: _repeatEveryWeek,
          onRepeatChanged: _onRepeatChanged,
          calendar: _calendarGrid(hasPastPills: false),
        ),

        if (_entries.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          _DayWiseArrivalTimeSection(
            entries: _entries,
            onTimeChanged: _editEntryTime,
            onRemove: _removeEntry,
            title: widget.timesTitle ?? 'day_wise_arrival_time'.tr,
            subtitle: widget.timesSubtitle ?? 'choose_when_you_want_to_get_your_service'.tr,
          ),
        ],
      ],
    );
  }

  Widget _calendarGrid({required bool hasPastPills}) {
    return _CalendarGrid(
      monthLabel: DateConverter.formatMonthYear(_displayedMonth),
      days: _buildCalendarDays(),
      displayedMonth: _displayedMonth,
      selectedDates: _selectedDates,
      hasPastPills: hasPastPills,
      onPrevMonth: _prevMonth,
      onNextMonth: _nextMonth,
      onDateSelected: _onDateTapped,
    );
  }
}

class _RepeatCalendarCard extends StatelessWidget {
  final bool repeatEveryWeek;
  final ValueChanged<bool> onRepeatChanged;
  final Widget calendar;

  const _RepeatCalendarCard({required this.repeatEveryWeek, required this.onRepeatChanged, required this.calendar});

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    final Color disabled = Theme.of(context).disabledColor;

    return Container(
      decoration: BoxDecoration(
        color: disabled.withValues(alpha: 0.06),
        border: Border.all(color: disabled.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('repeat_this_every_week'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
                    const SizedBox(height: 2),

                    Text('check_this_to_repeat_selected_days_in_a_date_range'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: disabled)),
                  ],
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              SizedBox(
                width: 24, height: 24,
                child: Checkbox(
                  value: repeatEveryWeek,
                  onChanged: (v) => onRepeatChanged(v ?? false),
                  activeColor: primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  side: BorderSide(color: disabled, width: 1.5),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ]),
          ),

          if (repeatEveryWeek) ...[
            Divider(height: 1, color: disabled.withValues(alpha: 0.15)),
            Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: calendar,
            ),
          ],
        ],
      ),
    );
  }
}

class _TitledCalendarCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget calendar;
  const _TitledCalendarCard({required this.title, required this.subtitle, required this.calendar});

  @override
  Widget build(BuildContext context) {
    final Color disabled = Theme.of(context).disabledColor;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: disabled.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: 2),
        Text(subtitle, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: disabled)),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          ),
          child: calendar,
        ),
      ]),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final String monthLabel;
  final List<DateTime> days;
  final DateTime displayedMonth;
  final Set<DateTime> selectedDates;
  final bool hasPastPills;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final void Function(DateTime) onDateSelected;

  static const _dayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  const _CalendarGrid({required this.monthLabel, required this.days, required this.displayedMonth,
    required this.selectedDates, required this.hasPastPills,
    required this.onPrevMonth, required this.onNextMonth, required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    final Color disabled = Theme.of(context).disabledColor;

    return Column(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onPrevMonth,
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              child: Icon(Icons.arrow_back_ios_rounded, size: 14, color: disabled),
            ),
          ),
          Text(monthLabel, style: robotoMedium),
          GestureDetector(
            onTap: onNextMonth,
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: disabled),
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
                color: disabled,
              ),
            ),
          ),
        )).toList(),
      ),
      const SizedBox(height: Dimensions.paddingSizeSmall),

      for (int row = 0; row < days.length ~/ 7; row++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: List.generate(7, (col) {
              final date = days[row * 7 + col];
              final today = DateUtils.dateOnly(DateTime.now());
              final isOtherMonth = date.month != displayedMonth.month;
              final isPast = date.isBefore(today);
              final isDisabled = isPast || isOtherMonth;

              final bool isSelected = selectedDates.contains(DateUtils.dateOnly(date));

              BoxDecoration? cellDecoration;
              if (isSelected) {
                cellDecoration = BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                );
              } else if (isPast && hasPastPills) {
                cellDecoration = BoxDecoration(
                  color: disabled.withValues(alpha: 0.08),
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
                      child: Text('${date.day}',
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? Colors.white : isDisabled ? disabled : Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
    ]);
  }
}

class _DayWiseArrivalTimeSection extends StatelessWidget {
  final List<DayTimeEntry> entries;
  final void Function(int index) onTimeChanged;
  final void Function(int index) onRemove;
  final String title;
  final String subtitle;

  const _DayWiseArrivalTimeSection({required this.entries,
    required this.onTimeChanged, required this.onRemove, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
            const SizedBox(height: 2),
            Text(subtitle,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).disabledColor,
                )),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            ...List.generate(entries.length, (i) => Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
              child: _DayTimeRow(
                entry: entries[i],
                onTimeTap: () => onTimeChanged(i),
                onRemove: () => onRemove(i),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _DayTimeRow extends StatelessWidget {
  final DayTimeEntry entry;
  final VoidCallback onTimeTap;
  final VoidCallback onRemove;

  const _DayTimeRow({required this.entry, required this.onTimeTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).hintColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
      ),
      child: Row(children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateConverter.formatFullWeekday(entry.date),
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
            Text(DateConverter.formatDayMonthYear(entry.date),
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).disabledColor,
                )),
          ],
        ),
        const Spacer(),
        GestureDetector(
          onTap: onTimeTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge,
              vertical: Dimensions.paddingSizeSmall,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(DateConverter.formatTimeOfDay(entry.time), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                Icon(Icons.access_time_rounded, size: 16, color: Theme.of(context).disabledColor),
              ],
            ),
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        GestureDetector(
          onTap: onRemove,
          child: Container(
            width: 20, height: 20,
            alignment: Alignment.center,
            child: const CustomAssetImageWidget(Images.circularCrossIcon)
          ),
        ),
      ]),
    );
  }
}

// SUMMARY
// Multi-select calendar that lists each chosen date with its own time. Reports the chosen dates and times as they
// change. Used by the service booking screen and the pharmacy repeat schedule sheet.
