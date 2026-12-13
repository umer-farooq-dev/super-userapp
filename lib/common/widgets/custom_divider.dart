import 'package:flutter/material.dart';

class CustomDivider extends StatelessWidget {
  final double height;
  final double dashWidth;
  final Color color;
  final Axis axis;
  const CustomDivider({super.key, this.height = 1, this.dashWidth = 5, this.color = Colors.black, this.axis = Axis.horizontal});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashHeight = height;
        int dashCount = (boxWidth / (2 * dashWidth)).floor();
        // Counted from the width either way, so a short vertical run could not hold its dashes.
        if (axis == Axis.vertical && constraints.hasBoundedHeight && dashHeight > 0) {
          dashCount = dashCount.clamp(0, (constraints.maxHeight / dashHeight).floor());
        }
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: axis,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}