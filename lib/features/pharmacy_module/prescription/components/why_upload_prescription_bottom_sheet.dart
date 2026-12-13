import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_info_bottom_sheet.dart';

class WhyUploadPrescriptionBottomSheet extends StatelessWidget {
  const WhyUploadPrescriptionBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final Color? iconColor = Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7);
    return PharmacyInfoBottomSheet(title: 'why_upload_your_prescription'.tr, points: [
      PharmacyInfoPoint(leading: Icon(Icons.inventory_2_outlined, size: 16, color: iconColor), title: 'easy_ordering'.tr, description: 'easy_ordering_description'.tr),
      PharmacyInfoPoint(leading: Icon(Icons.visibility_outlined, size: 16, color: iconColor), title: 'pharmacist_review'.tr, description: 'pharmacist_review_description'.tr),
      PharmacyInfoPoint(leading: Icon(Icons.shield_outlined, size: 16, color: iconColor), title: 'secure_and_private'.tr, description: 'secure_and_private_description'.tr),
    ]);
  }
}

// SUMMARY
// Bottom sheet explaining why a customer should upload a prescription: easy ordering,
// pharmacist review, and secure, private handling.
