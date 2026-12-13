import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';
import 'package:sixam_mart/helper/repeat_order_dates_helper.dart';

enum RepeatBasis { weekly, monthly, custom }

class RepeatScheduleBottomSheet extends StatefulWidget {
  final RepeatBasis basis;
  final Set<int> initialWeekDays;
  final DateTimeRange? initialWeekRange;
  final Set<int> initialMonths;
  final int? initialMonthDay;
  final List<DayTimeEntry> initialCustomEntries;
  final void Function(Set<int> days, DateTimeRange? range)? onSavedWeekly;
  final void Function(Set<int> months, int day)? onSavedMonthly;
  final ValueChanged<List<DayTimeEntry>>? onSavedCustom;
  const RepeatScheduleBottomSheet({super.key, required this.basis, this.initialWeekDays = const {}, this.initialWeekRange,
    this.initialMonths = const {}, this.initialMonthDay, this.initialCustomEntries = const [], this.onSavedWeekly, this.onSavedMonthly, this.onSavedCustom,
  });

  static const List<String> monthKeys = [
    'january', 'february', 'march', 'april', 'may', 'june',
    'july', 'august', 'september', 'october', 'november', 'december',
  ];

  @override
  State<RepeatScheduleBottomSheet> createState() => _RepeatScheduleBottomSheetState();
}

class _RepeatScheduleBottomSheetState extends State<RepeatScheduleBottomSheet> {
  static const int _shortestMonthDays = 28;

  late final Set<int> _weekDays = {...widget.initialWeekDays};
  late bool _repeatEveryWeek = widget.initialWeekRange != null;
  late DateTime? _rangeStart = widget.initialWeekRange?.start;
  late DateTime? _rangeEnd = widget.initialWeekRange?.end;

  // The grid's indexes are 0 to 11, while the saved months are 1 to 12.
  late final Set<int> _monthIndexes = widget.initialMonths.map((int month) => month - 1).toSet();
  late int? _monthDay = widget.initialMonthDay;

  late List<DayTimeEntry> _customEntries = widget.initialCustomEntries;

  bool get _canSave => switch(widget.basis) {
    RepeatBasis.weekly => _weekDays.isNotEmpty,
    RepeatBasis.monthly => _monthIndexes.isNotEmpty && _monthDay != null,
    RepeatBasis.custom => _customEntries.isNotEmpty,
  };

  void _toggle(Set<int> selection, int index) {
    setState(() => selection.contains(index) ? selection.remove(index) : selection.add(index));
  }

  void _save() {
    Navigator.of(context).pop();
    switch(widget.basis) {
      case RepeatBasis.weekly:
        final bool hasRange = _repeatEveryWeek && _rangeStart != null && _rangeEnd != null;
        widget.onSavedWeekly?.call(_weekDays, hasRange ? DateTimeRange(start: _rangeStart!, end: _rangeEnd!) : null);
      case RepeatBasis.monthly:
        widget.onSavedMonthly?.call(_monthIndexes.map((int index) => index + 1).toSet(), _monthDay!);
      case RepeatBasis.custom:
        widget.onSavedCustom?.call(_customEntries);
    }
  }

  List<Widget> _weeklyContent() {
    return [
      RepeatCheckboxGrid(
        labels: RepeatOrderDatesHelper.dayKeys.map((String day) => day.tr).toList(),
        selected: _weekDays, isFilled: true,
        onToggle: (int index) => _toggle(_weekDays, index),
      ),
      const SizedBox(height: Dimensions.paddingSizeDefault),
      RepeatEveryWeekRow(checked: _repeatEveryWeek, onChanged: (bool checked) => setState(() => _repeatEveryWeek = checked)),
      if(_repeatEveryWeek) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),
        RepeatRangeCalendar(startDate: _rangeStart, endDate: _rangeEnd, onChanged: (DateTime? start, DateTime? end) => setState(() {
          _rangeStart = start;
          _rangeEnd = end;
        })),
      ],
      const SizedBox(height: Dimensions.paddingSizeDefault),
      _ScheduleNote(color: const Color(0xFFFFFBEB), before: 'you_will_receive_this_order_in_the_upcoming'.tr, bold: 'week_days'.tr, after: '.'),
    ];
  }

  List<Widget> _monthlyContent() {
    return [
      RepeatCheckboxGrid(
        labels: RepeatScheduleBottomSheet.monthKeys.map((String month) => month.tr).toList(),
        selected: _monthIndexes, isFilled: true,
        onToggle: (int index) => _toggle(_monthIndexes, index),
      ),
      const SizedBox(height: Dimensions.paddingSizeDefault),
      PharmacySectionCard(children: [
        Text('set_repeat_order_schedule'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: 2),
        Text(
          'choose_a_delivery_day_of_month_to_repeat_this_order'.tr,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        _DayOfMonthGrid(selectedDay: _monthDay, onSelect: (int day) => setState(() => _monthDay = day)),
      ]),
      const SizedBox(height: Dimensions.paddingSizeDefault),
      _ScheduleNote(
        color: const Color(0xFFFFFBEB), before: 'your_order_will_be_delivered'.tr,
        bold: 'monthly'.tr.toLowerCase(), after: ' ${'on_your_chosen_date'.tr}',
      ),
      if((_monthDay ?? 0) > _shortestMonthDays) ...[
        const SizedBox(height: Dimensions.paddingSizeSmall),
        _ScheduleNote(
          color: const Color(0xFFDCE7FB), before: 'if_selected_date_not_available_you_will_receive_on_the'.tr,
          bold: 'last_day_of_that_month'.tr, after: '.',
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PharmacyFullScreenBottomSheet(
      title: 'schedule_days_for_multiple_order'.tr,
      bottomBar: SheetActionBar(
        padding: EdgeInsets.zero,
        canSave: _canSave,
        saveLabel: widget.basis == RepeatBasis.custom ? 'confirm_days'.tr : null,
        onCancel: () => Navigator.of(context).pop(),
        onSave: _save,
      ),
      children: switch(widget.basis) {
        RepeatBasis.weekly => _weeklyContent(),
        RepeatBasis.monthly => _monthlyContent(),
        RepeatBasis.custom => [CustomDatesPicker(
          initialEntries: widget.initialCustomEntries,
          calendarTitle: 'select_days'.tr,
          calendarSubtitle: 'select_your_suitable_date_for_repeat_of_this_order'.tr,
          timesTitle: 'day_wise_delivery_time'.tr,
          timesSubtitle: 'choose_when_you_want_to_get_your_orders_on_selected_days'.tr,
          onChanged: (List<DayTimeEntry> entries) => setState(() => _customEntries = entries),
        )],
      },
    );
  }
}

class _DayOfMonthGrid extends StatelessWidget {
  final int? selectedDay;
  final ValueChanged<int> onSelect;
  const _DayOfMonthGrid({required this.selectedDay, required this.onSelect});

  static const int _daysPerRow = 7;
  static const double _dayBoxSize = 36;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final double cellWidth = (constraints.maxWidth / _daysPerRow).floorToDouble();
        return Wrap(
          alignment: WrapAlignment.center,
          runSpacing: Dimensions.paddingSizeExtraSmall,
          children: List.generate(31, (int index) {
            final int day = index + 1;
            final bool isSelected = day == selectedDay;
            return InkWell(
              onTap: () => onSelect(day),
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              child: SizedBox(
                width: cellWidth, height: _dayBoxSize,
                child: Center(child: Container(
                  height: _dayBoxSize, width: _dayBoxSize,
                  alignment: Alignment.center,
                  decoration: isSelected ? BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ) : null,
                  child: Text('$day', style: (isSelected ? robotoBold : robotoRegular).copyWith(color: isSelected ? Colors.white : null)),
                )),
              ),
            );
          }),
        );
      }),
    );
  }
}

class _ScheduleNote extends StatelessWidget {
  final Color color;
  final String before;
  final String bold;
  final String after;
  const _ScheduleNote({required this.color, required this.before, required this.bold, required this.after});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
      child: Text.rich(TextSpan(
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.black87),
        children: [
          TextSpan(text: '$before '),
          TextSpan(text: bold, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.black87)),
          TextSpan(text: after),
        ],
      )),
    );
  }
}

// SUMMARY
// Full-screen sheet that schedules a repeat order for the tab chosen on the checkout card. Weekly takes days and an
// optional date range. Monthly takes months and one delivery day. Custom takes any dates with a time for each.
