import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class OfferCardWidget extends StatelessWidget {
  final bool isHighlight;
  final IconData? iconData;
  final String label;
  final TextDirection? textDirection;
  const OfferCardWidget({super.key, this.iconData, required this.label, this.isHighlight = false, this.textDirection});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall, vertical: 2),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.error.withAlpha(isHighlight ? 255 : 25), borderRadius: BorderRadius.circular(Dimensions.radiusLarge),),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconData != null) ...[
            Icon(iconData, size: Dimensions.fontSizeSmall, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          ],

          Text(label, textDirection: textDirection, style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: isHighlight ? Colors.white : Theme.of(context).colorScheme.error),),
        ],
      ),
    );
  }
}
