import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class PharmacyRadioSegment<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T> onSelect;
  const PharmacyRadioSegment({super.key, required this.options, required this.selected, required this.onSelect});

  static const Duration _slideDuration = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = options.indexWhere(((T, String) option) => option.$1 == selected);
    final int lastIndex = options.length - 1;

    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Stack(children: [
        if(selectedIndex != -1)
          // One pill slides between options, so the old and new option never animate separately.
          Positioned.fill(child: AnimatedAlign(
            duration: _slideDuration,
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional(lastIndex == 0 ? 0 : -1 + 2 * selectedIndex / lastIndex, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / options.length,
              heightFactor: 1,
              child: DecoratedBox(decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              )),
            ),
          )),
        Row(children: options.map(((T, String) option) => _RadioSegmentOption(
          title: option.$2, selected: option.$1 == selected, duration: _slideDuration, onTap: () => onSelect(option.$1),
        )).toList()),
      ]),
    );
  }
}

class _RadioSegmentOption extends StatelessWidget {
  final String title;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;
  const _RadioSegmentOption({required this.title, required this.selected, required this.duration, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color activeColor = Theme.of(context).primaryColor;
    final Color inactiveColor = Theme.of(context).disabledColor;
    return Expanded(child: Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeExtraSmall),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, size: 20, color: selected ? activeColor : inactiveColor),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Flexible(child: AnimatedDefaultTextStyle(
              duration: duration,
              style: robotoRegular.copyWith(color: selected ? Theme.of(context).textTheme.bodyLarge?.color : inactiveColor),
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            )),
          ]),
        ),
      ),
    ));
  }
}

// SUMMARY
// Grey segmented control of radio options, with one white pill that slides to the selected option. Used for the
// pharmacy flow's delivery type, order type and repeat schedule choices.
