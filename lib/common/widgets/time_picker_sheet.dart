import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/sheet_action_bar.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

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

  // Pop before notifying: Get.back() only closes an open snackbar, which the callback may have raised.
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
          SheetHeader(
            title: 'arrival_time'.tr,
            subtitle: 'select_your_suitable_time'.tr,
            onClose: () => Get.back(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeSmall,
            ),
            child: TimePickerCard(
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

class SheetHeader extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final VoidCallback onClose;
  const SheetHeader({this.title, this.subtitle, required this.onClose});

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

class TimePickerCard extends StatelessWidget {
  final int hour;
  final int minute;
  final bool isPM;
  final FixedExtentScrollController hourController;
  final FixedExtentScrollController minuteController;
  final void Function(int) onHourChanged;
  final void Function(int) onMinuteChanged;
  final void Function(bool) onPeriodChanged;

  const TimePickerCard({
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

// SUMMARY
// Bottom sheet for picking a time of day with hour and minute wheels and an AM/PM toggle. Its header and time card
// are also used by the service date and time picker.
