import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_info_bottom_sheet.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class UnavailableItemsInfoBottomSheet extends StatelessWidget {
  const UnavailableItemsInfoBottomSheet({super.key});

  static const List<String> _pointKeys = [
    'unavailable_items_point', 'alternative_items_point', 'if_you_select_an_alternative', 'if_you_do_not_select_an_alternative',
  ];

  @override
  Widget build(BuildContext context) {
    return PharmacyInfoBottomSheet(
      title: 'what_are_unavailable_and_alternative_items'.tr,
      points: List.generate(_pointKeys.length, (index) => PharmacyInfoPoint(
        leading: Text('${index + 1}', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
        title: _pointKeys[index].tr,
        description: '${_pointKeys[index]}_description'.tr,
      )),
    );
  }
}

// SUMMARY
// Bottom sheet explaining unavailable and alternative items in four numbered points: what
// counts as unavailable, what an alternative is, and what happens when one is or isn't selected.
