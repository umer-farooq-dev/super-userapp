import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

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

// SUMMARY
// Checkbox grid for picking weekdays or months, and the "repeat every week" row with its checkbox. Used by the service
// weekly picker and the pharmacy repeat schedule sheet.
