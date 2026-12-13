import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/checkout/domain/models/coverage_list_model.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class PharmacyCoverageLine extends StatelessWidget {
  final CoverageOption? selectedCoverage;
  const PharmacyCoverageLine({super.key, required this.selectedCoverage});

  @override
  Widget build(BuildContext context) {
    final bool isSet = selectedCoverage != null;
    return Text.rich(
      TextSpan(children: <InlineSpan>[
        TextSpan(
          text: '${'area_zip_code'.tr}:  ',
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: isSet ? Theme.of(context).disabledColor : Theme.of(context).colorScheme.error,
          ),
        ),
        TextSpan(
          text: isSet ? selectedCoverage!.name ?? '' : 'not_set_yet'.tr,
          style: robotoMedium.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: isSet ? Theme.of(context).textTheme.bodyLarge?.color : Theme.of(context).colorScheme.error,
          ),
        ),
      ]),
    );
  }
}

// SUMMARY
// "Area/ZIP Code: <name>" line under a delivery address, shown in red as "Not set yet" until the
// customer picks one. Used by the pharmacy checkout and the prescription request overview.
