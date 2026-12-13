import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class PharmacyTitledBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  const PharmacyTitledBottomSheet({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, Dimensions.paddingSizeLarge),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Get.back(),
                  child: Container(
                    height: 36, width: 36,
                    decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            ]),
          ),
          Flexible(child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, 0, Dimensions.paddingSizeDefault, Dimensions.paddingSizeExtraLarge),
            child: child,
          )),
        ]),
      ),
    );
  }
}

// SUMMARY
// Frame for the pharmacy module's titled bottom sheets: rounded top, a close button and the title
// pinned at the top, and the sheet's own content scrolling below, at most 90% of the screen tall.
