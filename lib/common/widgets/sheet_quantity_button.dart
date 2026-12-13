import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';

class SheetQuantityButton extends StatelessWidget {
  final IconData icon;
  final Widget? iconWidget;
  final VoidCallback onTap;
  const SheetQuantityButton({super.key, required this.icon, this.iconWidget, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: Container(
        height: 42, width: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        ),
        child: iconWidget ?? Icon(icon, size: 28, color: Theme.of(context).textTheme.bodyLarge!.color),
      ),
    );
  }
}

// SUMMARY
// Square, softly tinted quantity step button used in the item bottom sheets' cart bar, showing a plus,
// minus or any custom icon and running its tap action.
