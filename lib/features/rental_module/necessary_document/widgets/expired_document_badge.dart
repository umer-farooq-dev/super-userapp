import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/theme/light_theme.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ExpiredDocumentBadge extends StatelessWidget {
  const ExpiredDocumentBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
      decoration: BoxDecoration(
        color: buttonBackgroundColorMap['canceled'],
        borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
      ),
      child: Text('expired'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: buttonTextColorMap['canceled'])),
    );
  }
}

// SUMMARY
// A small red label marking a rental document that has expired.
