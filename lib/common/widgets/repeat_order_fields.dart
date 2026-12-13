import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/day_time_entry.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class RepeatDateTimeField extends StatelessWidget {
  final String label;
  final String hint;
  final bool isHint;
  final IconData icon;
  final VoidCallback onTap;
  final Color? fillColor;

  const RepeatDateTimeField({super.key, required this.label, required this.hint,
    this.isHint = true, required this.icon, required this.onTap, this.fillColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
            const SizedBox(width: 2),
            Text('*', style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Colors.red,
            )),
          ],
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeSmall,
            ),
            decoration: BoxDecoration(
              color: fillColor,
              border: Border.all(
                  color: Theme.of(context).disabledColor.withValues(alpha: 0.4)),
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(hint,
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: isHint ? Theme.of(context).disabledColor : Theme.of(context).textTheme.bodyLarge?.color,
                      )),
                ),
                Icon(icon, size: 20, color: Theme.of(context).disabledColor),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class RepeatCustomEntriesList extends StatefulWidget {
  final List<DayTimeEntry> entries;
  final void Function(List<DayTimeEntry>) onUpdate;
  final bool isCard;

  const RepeatCustomEntriesList({super.key, required this.entries, required this.onUpdate, this.isCard = false});

  @override
  State<RepeatCustomEntriesList> createState() => _RepeatCustomEntriesListState();
}

class _RepeatCustomEntriesListState extends State<RepeatCustomEntriesList> {
  bool _isExpanded = true;

  Future<void> _editTime(int index) async {
    final entry = widget.entries[index];
    final picked = await showTimePicker(context: context, initialTime: entry.time);
    if (picked != null) {
      final updated = List<DayTimeEntry>.from(widget.entries);
      updated[index] = DayTimeEntry(entry.date, time: picked);
      widget.onUpdate(updated);
    }
  }

  void _removeEntry(int index) {
    final updated = List<DayTimeEntry>.from(widget.entries);
    updated.removeAt(index);
    widget.onUpdate(updated);
  }

  @override
  Widget build(BuildContext context) {
    final Widget list = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          behavior: HitTestBehavior.opaque,
          child: Row(children: [
            Text(
              '${'selected_days_and_time'.tr} (${widget.entries.length})',
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
            ),
            const Spacer(),
            Icon(
              _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: Theme.of(context).disabledColor,
            ),
          ]),
        ),
        if (_isExpanded) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          ...List.generate(widget.entries.length, (i) => Column(children: [
            if (widget.isCard && i != 0) Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
              child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
            ),
            CustomEntryRow(
              entry: widget.entries[i],
              onEdit: () => _editTime(i),
              onRemove: () => _removeEntry(i),
            ),
          ])),
        ],
      ],
    );
    if (!widget.isCard) return list;
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: list,
    );
  }
}

class RepeatDateRangeInfoBox extends StatelessWidget {
  final DateTimeRange dateRange;
  final int totalOccurrences;
  final String message;

  const RepeatDateRangeInfoBox({super.key, required this.dateRange, required this.totalOccurrences, required this.message});

  @override
  Widget build(BuildContext context) {
    final String start = DateConverter.dateStringMonthYear(dateRange.start);
    final String end = DateConverter.dateStringMonthYear(dateRange.end);
    return RepeatInfoBox(parts: [
      ('${'date_range'.tr}  ', false),
      (start, true),
      (' ${'to'.tr.toLowerCase()} ', false),
      (end, true),
      ('. $message ', false),
      ('$totalOccurrences ${'times'.tr}', true),
      ('.', false),
    ]);
  }
}

class RepeatInfoBox extends StatelessWidget {
  final List<(String text, bool isBold)> parts;
  const RepeatInfoBox({super.key, required this.parts});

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
      child: Text.rich(TextSpan(
        children: parts.map(((String text, bool isBold) part) => TextSpan(
          text: part.$1,
          style: (part.$2 ? robotoBold : robotoRegular).copyWith(fontSize: Dimensions.fontSizeSmall),
        )).toList(),
      )),
    );
  }
}

class CustomEntryRow extends StatelessWidget {
  final DayTimeEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const CustomEntryRow({super.key,
    required this.entry, required this.onEdit, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Row(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              DateConverter.formatAbbreviatedWeekdayWithComma(entry.date),
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
            ),
            const SizedBox(width: Dimensions.paddingSizeExtraSmall),
            Text(
              DateConverter.formatDayMonthYear(entry.date),
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
            ),
          ],
        ),
        const Spacer(),
        Text(DateConverter.formatTimeOfDay(entry.time), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        GestureDetector(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SvgPicture.asset(Images.serviceEditIcon, width: 18, height: 18),
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        GestureDetector(
          onTap: onRemove,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SvgPicture.asset(Images.deleteServiceIcon, width: 18, height: 18),
          ),
        ),
      ]),
    );
  }
}

// SUMMARY
// Pieces of a repeat schedule card: the tappable date or time field, the list of chosen dates with their times, the
// row for one saved date, and the info boxes that summarise the schedule. Used by the service and pharmacy checkouts.
