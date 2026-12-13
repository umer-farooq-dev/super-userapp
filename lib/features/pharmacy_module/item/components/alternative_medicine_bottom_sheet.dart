import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_titled_bottom_sheet.dart';
import 'package:sixam_mart/features/pharmacy_module/common/widgets/medicine_result_card.dart';
import 'package:sixam_mart/util/dimensions.dart';

class AlternativeMedicineBottomSheet extends StatelessWidget {
  final List<Item> medicines;
  final void Function(Item medicine, Route<dynamic> sheetRoute) onMedicineTap;
  const AlternativeMedicineBottomSheet({super.key, required this.medicines, required this.onMedicineTap});

  @override
  Widget build(BuildContext context) {
    return PharmacyTitledBottomSheet(
      title: 'alternative_medicine_list'.tr,
      child: Column(children: List.generate(medicines.length, (index) => Column(children: [
        if(index != 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
            child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
          ),
        MedicineResultCard(
          item: medicines[index], index: index,
          onTap: () => onMedicineTap(medicines[index], ModalRoute.of(context)!),
        ),
      ]))),
    );
  }
}

// SUMMARY
// Bottom sheet listing a medicine's alternatives as medicine cards with a plain starting price. Tapping one hands it to the caller,
// which opens it with every pharmacy to choose from.
