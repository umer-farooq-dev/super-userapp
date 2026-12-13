import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class VerifiedChip extends StatelessWidget {
  const VerifiedChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(color: const Color(0xFF4285F4), borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.verified, color: Colors.white, size: 16),
        const SizedBox(width: 4),
        Text('Verified', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white)),
      ]),
    );
  }
}

// SUMMARY
// Blue "Verified" pill shown over a cover image to mark a verified seller or provider.
