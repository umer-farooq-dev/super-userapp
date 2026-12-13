import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class StatusTag extends StatelessWidget {
  final String label;
  final Color color;
  final Color? background;
  const StatusTag({super.key, required this.label, required this.color, this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: color)),
    );
  }
}

// SUMMARY
// The small tinted pill that labels a state on a trip — its status, whether the fare is paid, where
// a deposit claim has got to.
