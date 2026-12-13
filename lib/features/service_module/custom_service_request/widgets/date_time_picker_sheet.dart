import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DateTimePickerSheet extends StatefulWidget {
  final DateTime? initialDateTime;
  final void Function(DateTime)? onSaved;
  final bool isMultipleBooking;
  final void Function(DateTimeRange range, DateTime arrivalTime)? onSavedRange;
  final VoidCallback? onInstantService;
  final bool isWeeklyBooking;
  final void Function(Set<int> selectedDays, DateTimeRange? range, DateTime arrivalTime)? onSavedWeekly;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final DateTime? initialArrivalTime;
  final Set<int>? initialSelectedDays;
  final bool initialRepeatEveryWeek;
  // Checkout-only: enforce the service_module schedule time restriction (minimum
  // lead time) when the user saves a single scheduled booking.
  final bool enforceScheduleRestriction;

  const DateTimePickerSheet({super.key,
    this.initialDateTime, this.onSaved,
    this.isMultipleBooking = false, this.onSavedRange, this.onInstantService,
    this.isWeeklyBooking = false, this.onSavedWeekly,
    this.initialStartDate, this.initialEndDate, this.initialArrivalTime,
    this.initialSelectedDays, this.initialRepeatEveryWeek = false, this.enforceScheduleRestriction = false,
  });

  static Future<void> show(
    BuildContext context, {
    DateTime? initialDateTime,
    void Function(DateTime)? onSaved,
    bool isMultipleBooking = false,
    void Function(DateTimeRange, DateTime)? onSavedRange,
    VoidCallback? onInstantService,
    bool isWeeklyBooking = false,
    void Function(Set<int>, DateTimeRange?, DateTime)? onSavedWeekly,
    DateTime? initialStartDate,
    DateTime? initialEndDate,
    DateTime? initialArrivalTime,
    Set<int>? initialSelectedDays,
    bool initialRepeatEveryWeek = false,
    bool enforceScheduleRestriction = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DateTimePickerSheet(
        initialDateTime: initialDateTime,
        onSaved: onSaved,
        isMultipleBooking: isMultipleBooking,
        onSavedRange: onSavedRange,
        onInstantService: onInstantService,
        isWeeklyBooking: isWeeklyBooking,
        onSavedWeekly: onSavedWeekly,
        initialStartDate: initialStartDate,
        initialEndDate: initialEndDate,
        initialArrivalTime: initialArrivalTime,
        initialSelectedDays: initialSelectedDays,
        initialRepeatEveryWeek: initialRepeatEveryWeek,
        enforceScheduleRestriction: enforceScheduleRestriction,
      ),
    );
  }

  @override
  State<DateTimePickerSheet> createState() => _DateTimePickerSheetState();
}

List<DateTime> _calendarDays(DateTime month) {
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

(DateTime?, DateTime?) _nextRange(DateTime tapped, DateTime? start, DateTime? end) {
  if (start == null || end != null) return (tapped, null);
  return tapped.isBefore(start) ? (tapped, null) : (start, tapped);
}

class _DateTimePickerSheetState extends State<DateTimePickerSheet> {
  late DateTime _selectedDate;
  DateTime? _startDate;
  DateTime? _endDate;
  late DateTime _displayedMonth;
  final Set<int> _selectedDays = {};
  bool _repeatEveryWeek = false;
  late int _hour;
  late int _minute;
  late bool _isPM;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    final now = widget.initialDateTime ?? DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);

    // Pre-fill range
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
    _displayedMonth = widget.initialStartDate != null
        ? DateTime(widget.initialStartDate!.year, widget.initialStartDate!.month)
        : DateTime(now.year, now.month);

    // Pre-fill time picker
    final timeSource = widget.initialArrivalTime ?? now;
    final hour12 = timeSource.hour % 12;
    _hour = hour12 == 0 ? 12 : hour12;
    _minute = timeSource.minute;
    _isPM = timeSource.hour >= 12;
    _hourController = FixedExtentScrollController(initialItem: _hour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);

    // Pre-fill weekly state
    if (widget.initialSelectedDays != null) {
      _selectedDays.addAll(widget.initialSelectedDays!);
    }
    _repeatEveryWeek = widget.initialRepeatEveryWeek;
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _prevMonth() => setState(() =>
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1));

  void _nextMonth() => setState(() =>
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1));

  List<DateTime> _buildCalendarDays() => _calendarDays(_displayedMonth);

  void _onDateTapped(DateTime date) {
    final (DateTime? start, DateTime? end) = _nextRange(date, _startDate, _endDate);
    setState(() {
      _startDate = start;
      _endDate = end;
    });
  }

  /// Dismisses the sheet. Deliberately not `Get.back()`: that short-circuits
  /// when a snackbar is open — it closes the snackbar and returns *without*
  /// popping (a GetX 4 compatibility shim in extension_navigation.dart). Since
  /// this sheet both shows snackbars itself and hands off to callbacks that do,
  /// the pop has to be immune to that. `Navigator.pop` targets this route only.
  void _dismiss() => Navigator.of(context).pop();

  /// Closes the sheet *before* notifying the caller, so a toast raised by the
  /// callback (e.g. the schedule-conflict warning) lands on the screen behind
  /// rather than being wiped out by this sheet's own teardown. Validation that
  /// should keep the sheet open therefore has to run before the dismiss.
  void _onSave() {
    final hour24 = _isPM ? (_hour % 12) + 12 : _hour % 12;
    if (widget.isWeeklyBooking) {
      if (_selectedDays.isEmpty) return;
      final range = (_repeatEveryWeek && _startDate != null && _endDate != null)
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null;
      final now = DateTime.now();
      final arrivalTime = DateTime(now.year, now.month, now.day, hour24, _minute);
      final Set<int> days = Set.of(_selectedDays);
      _dismiss();
      widget.onSavedWeekly?.call(days, range, arrivalTime);
      return;
    }
    if (widget.isMultipleBooking) {
      if (_startDate == null || _endDate == null) return;
      final arrivalTime = DateTime(_startDate!.year, _startDate!.month, _startDate!.day, hour24, _minute);
      final DateTimeRange range = DateTimeRange(start: _startDate!, end: _endDate!);
      _dismiss();
      widget.onSavedRange?.call(range, arrivalTime);
      return;
    }
    final DateTime composed = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, hour24, _minute);
    // Runs first — it shows its own snackbar and keeps the sheet open on failure.
    if (widget.enforceScheduleRestriction && _violatesScheduleRestriction(composed)) return;
    _dismiss();
    widget.onSaved?.call(composed);
  }

  /// Returns true (and shows a snackbar) when [composed] is sooner than the
  /// service_module minimum lead time. No-op unless the restriction is active.
  bool _violatesScheduleRestriction(DateTime composed) {
    final ServiceModuleConfig? config = Get.find<SplashController>().configModel?.serviceModule;
    if (config?.scheduleTimeRestrictionStatus != true || (config?.scheduleTimeRestrictionValue ?? 0) <= 0) {
      return false;
    }
    final Duration lead = DateConverter.scheduleRestrictionLeadTime(config!.scheduleTimeRestrictionValue, config.scheduleTimeRestrictionUnit);
    if (DateConverter.isBeforeScheduleLeadTime(composed, lead)) {
      showCustomSnackBar('${'you_can_not_schedule_before'.tr} ${DateConverter.earliestScheduleLabel(lead)}');
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Dimensions.radiusExtraLarge),
        ),
      ),
      child: widget.isWeeklyBooking ? _buildWeeklyContent(context) : _buildDefaultContent(context),
    );
  }

  List<Widget> _weeklyChildren() {
    return [
      RepeatCheckboxGrid(
        labels: _weekdayKeys.map((String day) => day.tr).toList(),
        selected: _selectedDays,
        onToggle: (i) => setState(() {
          _selectedDays.contains(i) ? _selectedDays.remove(i) : _selectedDays.add(i);
        }),
      ),
      const SizedBox(height: Dimensions.paddingSizeDefault),
      RepeatEveryWeekRow(
        checked: _repeatEveryWeek,
        onChanged: (v) => setState(() => _repeatEveryWeek = v),
      ),
      if (_repeatEveryWeek) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),
        _CalendarCard(
          monthLabel: DateConverter.formatMonthYear(_displayedMonth),
          days: _buildCalendarDays(),
          displayedMonth: _displayedMonth,
          selectedDate: _selectedDate,
          startDate: _startDate,
          endDate: _endDate,
          isRangeMode: true,
          onPrevMonth: _prevMonth,
          onNextMonth: _nextMonth,
          onDateSelected: _onDateTapped,
        ),
      ],
      const SizedBox(height: Dimensions.paddingSizeDefault),
      const _WeeklyInfoBox(),
    ];
  }

  Widget _buildWeeklyContent(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHeader(
            title: 'schedule_days'.tr,
            subtitle: 'your_service_booking_date'.tr,
            onClose: () => Get.back(),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeSmall,
              ),
              child: Column(children: _weeklyChildren()),
            ),
          ),
          SheetActionBar(
            canSave: _selectedDays.isNotEmpty,
            onCancel: () => Get.back(),
            onSave: _onSave,
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHeader(onClose: () => Get.back()),
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Column(children: [
              _CalendarCard(
                monthLabel: DateConverter.formatMonthYear(_displayedMonth),
                days: _buildCalendarDays(),
                displayedMonth: _displayedMonth,
                selectedDate: _selectedDate,
                startDate: _startDate,
                endDate: _endDate,
                isRangeMode: widget.isMultipleBooking,
                onPrevMonth: _prevMonth,
                onNextMonth: _nextMonth,
                onDateSelected: widget.isMultipleBooking
                    ? _onDateTapped
                    : (d) => setState(() => _selectedDate = d),
              ),
              // Single scheduled booking picks date + time together; multiple
              // booking uses a dedicated time-only sheet, so the drum is hidden.
              if (!widget.isMultipleBooking) ...[
                const SizedBox(height: Dimensions.paddingSizeDefault),
                _TimePickerCard(
                  hour: _hour,
                  minute: _minute,
                  isPM: _isPM,
                  hourController: _hourController,
                  minuteController: _minuteController,
                  onHourChanged: (i) => setState(() => _hour = i + 1),
                  onMinuteChanged: (i) => setState(() => _minute = i),
                  onPeriodChanged: (isPM) => setState(() => _isPM = isPM),
                ),
              ],
            ]),
          ),
        SheetActionBar(
          canSave: widget.isMultipleBooking ? (_startDate != null && _endDate != null) : true,
          onInstantService: widget.onInstantService != null ? () { Get.back(); widget.onInstantService!.call(); } : null,
          onCancel: () => Get.back(),
          onSave: _onSave,
        ),
      ],
    );
  }
}

/// A lightweight, time-only bottom sheet. Reuses the same drum picker + AM/PM
/// toggle as [DateTimePickerSheet] so tapping an "arrival time" field only asks
/// for a time — no calendar.
class TimePickerSheet extends StatefulWidget {
  final DateTime? initialTime;
  final void Function(DateTime time) onSaved;

  const TimePickerSheet({super.key, this.initialTime, required this.onSaved});

  static Future<void> show(
    BuildContext context, {
    DateTime? initialTime,
    required void Function(DateTime) onSaved,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TimePickerSheet(initialTime: initialTime, onSaved: onSaved),
    );
  }

  @override
  State<TimePickerSheet> createState() => _TimePickerSheetState();
}

class _TimePickerSheetState extends State<TimePickerSheet> {
  late int _hour;
  late int _minute;
  late bool _isPM;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    final timeSource = widget.initialTime ?? DateTime.now();
    final hour12 = timeSource.hour % 12;
    _hour = hour12 == 0 ? 12 : hour12;
    _minute = timeSource.minute;
    _isPM = timeSource.hour >= 12;
    _hourController = FixedExtentScrollController(initialItem: _hour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  /// Closes before notifying, and pops via [Navigator] rather than `Get.back()`
  /// — see [_DateTimePickerSheetState._dismiss] for why both matter when the
  /// callback shows a snackbar. This is the sheet behind the "arrival time"
  /// field, so it is the one that most often triggers the conflict toast.
  void _onSave() {
    final hour24 = _isPM ? (_hour % 12) + 12 : _hour % 12;
    final now = DateTime.now();
    final DateTime time = DateTime(now.year, now.month, now.day, hour24, _minute);
    Navigator.of(context).pop();
    widget.onSaved(time);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Dimensions.radiusExtraLarge),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHeader(
            title: 'arrival_time'.tr,
            subtitle: 'select_your_suitable_time'.tr,
            onClose: () => Get.back(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeSmall,
            ),
            child: _TimePickerCard(
              hour: _hour,
              minute: _minute,
              isPM: _isPM,
              hourController: _hourController,
              minuteController: _minuteController,
              onHourChanged: (i) => setState(() => _hour = i + 1),
              onMinuteChanged: (i) => setState(() => _minute = i),
              onPeriodChanged: (isPM) => setState(() => _isPM = isPM),
            ),
          ),
          SheetActionBar(
            onCancel: () => Get.back(),
            onSave: _onSave,
          ),
        ],
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final VoidCallback onClose;
  const _SheetHeader({this.title, this.subtitle, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge,
        Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall,
      ),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title ?? 'select_date_and_time'.tr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).disabledColor,
                    )),
              ],
            ],
          ),
        ),
        GestureDetector(
          onTap: onClose,
          child: Container(
            height: 28, width: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close, size: 16, color: Theme.of(context).disabledColor),
          ),
        ),
      ]),
    );
  }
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
    return _CalendarCard(
      monthLabel: DateConverter.formatMonthYear(_month),
      days: _calendarDays(_month),
      displayedMonth: _month,
      selectedDate: DateTime.now(),
      startDate: widget.startDate,
      endDate: widget.endDate,
      isRangeMode: true,
      onPrevMonth: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
      onNextMonth: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
      onDateSelected: (DateTime date) {
        final (DateTime? start, DateTime? end) = _nextRange(date, widget.startDate, widget.endDate);
        widget.onChanged(start, end);
      },
    );
  }
}

class _CalendarCard extends StatelessWidget {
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

  const _CalendarCard({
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

class _TimePickerCard extends StatelessWidget {
  final int hour;
  final int minute;
  final bool isPM;
  final FixedExtentScrollController hourController;
  final FixedExtentScrollController minuteController;
  final void Function(int) onHourChanged;
  final void Function(int) onMinuteChanged;
  final void Function(bool) onPeriodChanged;

  const _TimePickerCard({
    required this.hour, required this.minute, required this.isPM,
    required this.hourController, required this.minuteController,
    required this.onHourChanged, required this.onMinuteChanged, required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeExtraSmall,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(children: [
        Text('arrival_time'.tr, style: robotoMedium),
        const Spacer(),
        _DrumPicker(
          controller: hourController,
          itemCount: 12,
          selectedIndex: hour - 1,
          labelBuilder: (i) => (i + 1).toString().padLeft(2, '0'),
          onChanged: onHourChanged,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          child: Text(':', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
        ),
        _DrumPicker(
          controller: minuteController,
          itemCount: 60,
          selectedIndex: minute,
          labelBuilder: (i) => i.toString().padLeft(2, '0'),
          onChanged: onMinuteChanged,
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault),
        _AmPmToggle(isPM: isPM, onChanged: onPeriodChanged),
      ]),
    );
  }
}

class _DrumPicker extends StatelessWidget {
  final FixedExtentScrollController controller;
  final int itemCount;
  final int selectedIndex;
  final String Function(int) labelBuilder;
  final void Function(int) onChanged;

  const _DrumPicker({
    required this.controller, required this.itemCount, required this.selectedIndex,
    required this.labelBuilder, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 90,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 30,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: itemCount,
          builder: (_, i) {
            final isSelected = i == selectedIndex;
            return Center(
              child: Text(
                labelBuilder(i),
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: isSelected ? Dimensions.fontSizeExtraLarge : Dimensions.fontSizeSmall,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected
                      ? Theme.of(context).textTheme.bodyLarge?.color
                      : Theme.of(context).disabledColor,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


class _AmPmToggle extends StatelessWidget {
  final bool isPM;
  final void Function(bool) onChanged;

  const _AmPmToggle({required this.isPM, required this.onChanged});

  static const Duration _animationDuration = Duration(milliseconds: 250);
  static const double _segmentWidth = 45;
  static const double _segmentHeight = 40;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(Dimensions.radiusMedium + 3),
      ),
      child: SizedBox(
        width: _segmentWidth * 2,
        height: _segmentHeight,
        child: Stack(children: [
          // Sliding pill that animates behind the selected segment.
          AnimatedPositioned(
            duration: _animationDuration,
            curve: Curves.easeOutCubic,
            left: isPM ? _segmentWidth : 0,
            top: 0,
            child: Container(
              width: _segmentWidth,
              height: _segmentHeight,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              ),
            ),
          ),
          Row(children: [
            _PeriodButton(
              label: 'am'.tr, isSelected: !isPM, width: _segmentWidth, height: _segmentHeight,
              duration: _animationDuration, onTap: () => onChanged(false),
            ),
            _PeriodButton(
              label: 'pm'.tr, isSelected: isPM, width: _segmentWidth, height: _segmentHeight,
              duration: _animationDuration, onTap: () => onChanged(true),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final double width;
  final double height;
  final Duration duration;
  final VoidCallback onTap;

  const _PeriodButton({required this.label, required this.isSelected, required this.width, required this.height, required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        height: height,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: duration,
            curve: Curves.easeOutCubic,
            style: robotoBold.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: isSelected ? Theme.of(context).cardColor : Theme.of(context).textTheme.bodyMedium?.color,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

// ─── Weekly-mode widgets ──────────────────────────────────────────────────────

const List<String> _weekdayKeys = [
  'saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday',
];

class RepeatCheckboxGrid extends StatelessWidget {
  final List<String> labels;
  final Set<int> selected;
  final void Function(int index) onToggle;
  final bool isFilled;

  const RepeatCheckboxGrid({super.key, required this.labels, required this.selected, required this.onToggle, this.isFilled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: isFilled ? Theme.of(context).disabledColor.withValues(alpha: 0.1) : null,
        border: isFilled ? null : Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
          childAspectRatio: 6,
        ),
        itemCount: labels.length,
        itemBuilder: (_, i) {
          final isSelected = selected.contains(i);
          return GestureDetector(
            onTap: () => onToggle(i),
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (_) => onToggle(i),
                    activeColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    side: BorderSide(
                      color: Theme.of(context).disabledColor,
                      width: 1.5,
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                Text(
                  labels[i],
                  style: (isSelected && !isFilled ? robotoBold : robotoRegular).copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: isFilled && !isSelected ? Theme.of(context).disabledColor : null,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class RepeatEveryWeekRow extends StatelessWidget {
  final bool checked;
  final ValueChanged<bool> onChanged;

  const RepeatEveryWeekRow({super.key, required this.checked, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('repeat_this_every_week'.tr,
                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
                const SizedBox(height: 2),
                Text('check_this_to_repeat_selected_days_in_a_date_range'.tr,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).disabledColor,
                    )),
              ],
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: checked,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              side: BorderSide(color: Theme.of(context).disabledColor, width: 1.5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyInfoBox extends StatelessWidget {
  const _WeeklyInfoBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Text.rich(
        TextSpan(
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
          children: [
            TextSpan(text: '${'you_will_receive_this_services_in_the_upcoming'.tr} '),
            TextSpan(
              text: 'week_days'.tr,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
            ),
            const TextSpan(text: '.'),
          ],
        ),
      ),
    );
  }
}

// ─── Action bar ───────────────────────────────────────────────────────────────

class SheetActionBar extends StatelessWidget {
  final bool canSave;
  final VoidCallback? onInstantService;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final EdgeInsets? padding;
  final String? saveLabel;

  const SheetActionBar({super.key,
    this.canSave = true, this.onInstantService,
    required this.onCancel, required this.onSave, this.padding, this.saveLabel,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMultipleBooking = onInstantService != null;

    return Container(
      padding: padding ?? EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeDefault,
        MediaQuery.paddingOf(context).bottom + Dimensions.paddingSizeDefault,
      ),
      child: isMultipleBooking
          ? Row(children: [
              ElevatedButton(
                onPressed: onInstantService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceBright,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeDefault,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                ),
                child: Text('instant_service'.tr,
                    style: robotoBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
              ),
              const Spacer(),
              TextButton(
                onPressed: onCancel,
                child: Text('cancel'.tr,
                    style: robotoBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              ElevatedButton(
                onPressed: canSave ? onSave : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  disabledBackgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeLarge,
                    vertical: Dimensions.paddingSizeDefault,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                ),
                child: Text('save'.tr, style: robotoBold.copyWith(color: Colors.white)),
              ),
            ])
          : Row(children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surfaceBright,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                  ),
                  child: Text('cancel'.tr, style: robotoBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              Expanded(
                child: ElevatedButton(
                  onPressed: canSave ? onSave : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    disabledBackgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                  ),
                  child: Text(saveLabel ?? 'save'.tr, style: robotoBold.copyWith(color: Colors.white)),
                ),
              ),
            ]),
    );
  }
}

// SUMMARY
// Date and time picker sheets for service bookings: a single date and time, a date range, or weekly days, plus a
// time-only sheet. Its checkbox grid, repeat row, range calendar and action bar are shared with the pharmacy's
// repeat schedule sheet.
