import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';
import 'package:sixam_mart/helper/repeat_order_dates_helper.dart';

class PharmacyRepeatOrderSection extends StatefulWidget {
  const PharmacyRepeatOrderSection({super.key});

  @override
  State<PharmacyRepeatOrderSection> createState() => _PharmacyRepeatOrderSectionState();
}

class _PharmacyRepeatOrderSectionState extends State<PharmacyRepeatOrderSection> {
  RepeatBasis _basis = RepeatBasis.weekly;
  Set<int> _weeklyDays = {};
  DateTimeRange? _weeklyRange;
  Set<int> _months = {};
  int? _monthlyDay;
  List<DayTimeEntry> _customEntries = [];
  DateTime? _time;

  PharmacyCheckoutController get _pharmacyCheckoutController => Get.find<PharmacyCheckoutController>();

  @override
  void initState() {
    super.initState();
    _pharmacyCheckoutController.setRepeatSchedule(_basis.name, const []);
    WidgetsBinding.instance.addPostFrameCallback((_) => _pharmacyCheckoutController.prepareRepeatOrder());
  }

  List<DateTime> get _dates {
    final DateTime now = DateTime.now();
    return switch(_basis) {
      RepeatBasis.weekly => _time == null ? const [] : RepeatOrderDatesHelper.weekly(_weeklyDays, _weeklyRange, _time!, now),
      RepeatBasis.monthly => _time == null || _monthlyDay == null ? const [] : RepeatOrderDatesHelper.monthly(_months, _monthlyDay!, _time!, now),
      RepeatBasis.custom => _customEntries.map((DayTimeEntry entry) => DateTime(
        entry.date.year, entry.date.month, entry.date.day, entry.time.hour, entry.time.minute,
      )).toList(),
    };
  }

  void _update(VoidCallback change) {
    setState(change);
    _pharmacyCheckoutController.setRepeatSchedule(_basis.name, _dates);
  }

  void _pickSchedule() {
    PharmacyFullScreenBottomSheet.show(context, isRounded: true, RepeatScheduleBottomSheet(
      basis: _basis,
      initialWeekDays: _weeklyDays,
      initialWeekRange: _weeklyRange,
      initialMonths: _months,
      initialMonthDay: _monthlyDay,
      initialCustomEntries: _customEntries,
      onSavedWeekly: (Set<int> days, DateTimeRange? range) => _update(() {
        _weeklyDays = days;
        _weeklyRange = range;
      }),
      onSavedMonthly: (Set<int> months, int day) => _update(() {
        _months = months;
        _monthlyDay = day;
      }),
      onSavedCustom: (List<DayTimeEntry> entries) => _update(() => _customEntries = entries),
    ));
  }

  void _pickTime() {
    TimePickerSheet.show(context, initialTime: _time, onSaved: (time) => _update(() => _time = time));
  }

  @override
  Widget build(BuildContext context) {
    final bool isCustom = _basis == RepeatBasis.custom;
    final int customDays = _customEntries.length;
    final Color cardColor = Theme.of(context).cardColor;
    final String monthlySchedule = _monthlyDay == null ? '' : '$_monthlyDay • ${(_months.toList()..sort()).map((int month) => RepeatScheduleBottomSheet.monthKeys[month - 1].tr).join(', ')}';
    final String weeklyDays = (_weeklyDays.toList()..sort()).map((int day) => RepeatOrderDatesHelper.dayKeys[day].tr).join(', ');

    return PharmacyCustomCardCheckout(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('order_repeatedly_based_on'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        PharmacyRadioSegment<RepeatBasis>(
          options: [(RepeatBasis.weekly, 'weekly'.tr), (RepeatBasis.monthly, 'monthly'.tr), (RepeatBasis.custom, 'custom'.tr)],
          selected: _basis,
          onSelect: (RepeatBasis basis) => _update(() => _basis = basis),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text((isCustom ? 'select_order' : 'select_date_and_time').tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: 2),
            Text(
              'select_your_suitable_date_time_to_repeat_this_order'.tr,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            if(_basis == RepeatBasis.weekly)
              RepeatDateTimeField(
                label: 'select_days'.tr, hint: weeklyDays.isNotEmpty ? weeklyDays : 'Ex: Sunday, Friday', isHint: weeklyDays.isEmpty,
                icon: Icons.calendar_month_outlined, onTap: _pickSchedule, fillColor: cardColor,
              ),
            if(_basis == RepeatBasis.monthly)
              RepeatDateTimeField(
                label: 'select_date'.tr, hint: monthlySchedule.isNotEmpty ? monthlySchedule : 'Ex: 15 • January, February', isHint: monthlySchedule.isEmpty,
                icon: Icons.calendar_month_outlined, onTap: _pickSchedule, fillColor: cardColor,
              ),
            if(isCustom) ...[
              RepeatDateTimeField(
                label: 'date_and_time_select'.tr, hint: customDays > 0 ? '$customDays ${'days_selected'.tr}' : 'Ex: 20 Jul 26',
                icon: Icons.calendar_month_outlined, onTap: _pickSchedule, fillColor: cardColor,
              ),
              if(customDays > 0) ...[
                const SizedBox(height: Dimensions.paddingSizeDefault),
                RepeatCustomEntriesList(isCard: true, entries: _customEntries, onUpdate: (entries) => _update(() => _customEntries = entries)),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                RepeatInfoBox(parts: [
                  ('$customDays ${'days'.tr}', true),
                  (' ${'selected_for_repeat_this_order'.tr}. ${'you_will_receive_this_order_total'.tr} ', false),
                  ('$customDays ${'times'.tr}', true),
                  ('.', false),
                ]),
              ],
            ] else ...[
              const SizedBox(height: Dimensions.paddingSizeDefault),
              RepeatDateTimeField(
                label: 'select_time'.tr, hint: _time != null ? DateConverter.convertDateTimeToTime(_time!) : 'Ex: 06:00 PM', isHint: _time == null,
                icon: Icons.access_time_rounded, onTap: _pickTime, fillColor: cardColor,
              ),
            ],
          ]),
        ),

        if(_basis == RepeatBasis.monthly && _monthlyDay != null && _time != null) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          RepeatInfoBox(parts: [
            (DateConverter.ordinalDay(_monthlyDay!), true),
            (' ${'of_each_selected_month_at'.tr} ', false),
            ('${DateConverter.convertDateTimeToTime(_time!)}.', true),
            (' ${'you_will_receive_this_order_total'.tr} ', false),
            ('${_months.length} ${'times'.tr}.', true),
          ]),
        ],

        if(_basis == RepeatBasis.weekly && _weeklyRange != null && _dates.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          RepeatDateRangeInfoBox(
            dateRange: _weeklyRange!,
            totalOccurrences: _dates.length,
            message: 'you_will_receive_this_order_total'.tr,
          ),
        ],
      ]),
    );
  }
}

// SUMMARY
// Repeat order card for a pharmacy checkout's Multiple order type. Holds the Weekly, Monthly or Custom choice with its
// days or date and time, summarises it, and gives the controller the delivery dates the order is placed with.
