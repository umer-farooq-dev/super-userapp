import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/controllers/pharmacy_checkout_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_full_screen_bottomsheet.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/components/upload_files_button_sheet_widget.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/components/why_upload_prescription_bottom_sheet.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class PrescriptionUploadSection extends StatelessWidget {
  const PrescriptionUploadSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PharmacyCheckoutController>(builder: (pharmacyCheckoutController) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('upload_your_prescription'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Get.bottomSheet(const WhyUploadPrescriptionBottomSheet(), isScrollControlled: true),
            child: Image.asset(Images.helpCircle, height: 20, width: 20),
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(
          'prescription_supported_files_hint'.tr,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        if(pharmacyCheckoutController.pickedPrescriptions.length < PharmacyCheckoutController.maxPrescriptionFileCount)
          _UploadArea(onTap: () => Get.bottomSheet(const UploadPrescriptionFilesButtonSheetWidget())),

        if(pharmacyCheckoutController.pickedPrescriptions.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: Dimensions.paddingSizeExtraSmall, mainAxisSpacing: Dimensions.paddingSizeSmall,
            ),
            itemCount: pharmacyCheckoutController.pickedPrescriptions.length,
            itemBuilder: (context, index) => _PrescriptionThumbnail(
              file: pharmacyCheckoutController.pickedPrescriptions[index],
              onRemove: () => pharmacyCheckoutController.removePrescriptionImage(index),
            ),
          ),
        ],
      ]);
    });
  }
}

class _UploadArea extends StatelessWidget {
  final VoidCallback onTap;
  const _UploadArea({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Colors.blue.shade600;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          color: accentColor.withValues(alpha: 0.6),
          dashPattern: const [6, 4],
          radius: const Radius.circular(Dimensions.radiusDefault),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: Dimensions.paddingSizeDefault),
          child: Column(children: [
            CustomAssetImageWidget(Images.presUploadIcon, height: 40, width: 40, color: accentColor),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            RichText(text: TextSpan(children: [
              TextSpan(text: 'tap_to_upload'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color)),
              TextSpan(text: ' *', style: robotoMedium.copyWith(color: Theme.of(context).colorScheme.error)),
            ])),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(
              '${'prescription_file_type_hint'.tr}  •  ${'max_2_mb'.tr}', textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
            ),
          ]),
        ),
      ),
    );
  }
}

class _PrescriptionThumbnail extends StatelessWidget {
  final XFile file;
  final VoidCallback onRemove;
  const _PrescriptionThumbnail({required this.file, required this.onRemove});

  static const double _removeButtonSize = 26;

  @override
  Widget build(BuildContext context) {
    final Color errorColor = Theme.of(context).colorScheme.error;
    return Stack(children: [
      // Inset so the remove button can straddle the corner and still receive taps.
      Positioned.fill(
        top: _removeButtonSize / 2, right: _removeButtonSize / 2,
        child: PrescriptionImageCard(file: file),
      ),
      Positioned(
        top: Dimensions.paddingSizeExtraSmall, right: Dimensions.paddingSizeExtraSmall,
        child: InkWell(
          onTap: onRemove,
          customBorder: const CircleBorder(),
          child: Container(
            height: _removeButtonSize, width: _removeButtonSize,
            decoration: const BoxDecoration(color: Color(0xFFFFE0DE), shape: BoxShape.circle),
            child: Icon(Icons.close, size: 16, color: errorColor),
          ),
        ),
      ),
    ]);
  }
}

// SUMMARY
// Prescription upload block shared by the prescription request sheet and the cart checkout. Shows the title,
// supported-files hint and upload area, and the picked images with a way to remove each one.
