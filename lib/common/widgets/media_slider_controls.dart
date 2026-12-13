import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';

class MediaSliderControls extends StatelessWidget {
  final int count;
  final int currentIndex;
  const MediaSliderControls({super.key, required this.count, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    if(count < 2) {
      return const SizedBox();
    }
    return Align(alignment: Alignment.bottomCenter, child: Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(count, (index) {
        final bool isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 6, width: isActive ? 18 : 6,
          decoration: BoxDecoration(
            color: isActive ? Theme.of(context).primaryColor : Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(3),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 3)],
          ),
        );
      })),
    ));
  }
}

// SUMMARY
// Page dots along the bottom of a swipeable media slider, the active dot stretched into a pill.
// Shows nothing when there is only one item to slide.
