import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class UploadedPrescriptionSection extends StatelessWidget {
  final VoidCallback onView;
  const UploadedPrescriptionSection({super.key, required this.onView});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('upload_prescription'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
      Text(
        'prescription_supported_files_hint'.tr,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
      ),
      const SizedBox(height: Dimensions.paddingSizeDefault),
      PrescriptionUploadedBanner(onView: onView),
    ]);
  }
}

class PrescriptionUploadedBanner extends StatelessWidget {
  final VoidCallback onView;
  const PrescriptionUploadedBanner({super.key, required this.onView});

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Colors.blue.shade600;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(children: [
        Icon(Icons.description_outlined, size: 20, color: accentColor),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Flexible(child: Text('prescription_has_been_uploaded'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault))),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        InkWell(
          onTap: onView,
          child: Text('view'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: accentColor)),
        ),
      ]),
    );
  }
}

// SUMMARY
// "Upload Prescription" block for a prescription already uploaded: the title, the supported-files
// hint and a banner confirming the upload with a View link, which is also usable on its own.
