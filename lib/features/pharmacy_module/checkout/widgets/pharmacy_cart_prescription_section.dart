import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';

class PharmacyCartPrescriptionSection extends StatelessWidget {
  const PharmacyCartPrescriptionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PharmacyCheckoutController>(builder: (pharmacyCheckoutController) {
      final bool isUploaded = pharmacyCheckoutController.pickedPrescriptions.isNotEmpty;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('upload_prescription'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(
              'prescription_supported_files_hint'.tr,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
            ),
          ])),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          InkWell(
            onTap: () => PharmacyFullScreenBottomSheet.show(context, const CartPrescriptionBottomSheet()),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            child: Container(
              height: 40, width: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
              child: isUploaded ? Icon(Icons.edit_outlined, size: 22, color: Colors.blue.shade600) : const Icon(Icons.add, size: 24),
            ),
          ),
        ]),
        if(isUploaded) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          PrescriptionUploadedBanner(onView: () => PharmacyFullScreenBottomSheet.show(
            context, UploadedPrescriptionBottomSheet.files(files: pharmacyCheckoutController.pickedPrescriptions),
          )),
        ],
      ]);
    });
  }
}

// SUMMARY
// Checkout card for a cart's prescription. Shows the title and supported-files hint with an add button that
// opens the prescription sheet, and once files are picked an edit button and a banner with a View link.
