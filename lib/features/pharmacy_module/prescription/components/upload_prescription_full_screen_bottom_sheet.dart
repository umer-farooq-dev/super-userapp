import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/checkout/controllers/checkout_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/controllers/pharmacy_checkout_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_full_screen_bottomsheet.dart';
import 'package:sixam_mart/features/pharmacy_module/common/widgets/prescription_upload_section.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/screen/request_overview_screen.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class UploadPrescriptionBottomSheet extends StatelessWidget {
  const UploadPrescriptionBottomSheet({super.key});

  static Future<void> show(BuildContext context) async {
    final PharmacyCheckoutController pharmacyCheckoutController = Get.find<PharmacyCheckoutController>();
    // The instruction is shared with checkout, which can leave one picked before this sheet opens.
    pharmacyCheckoutController.clearPrescriptionRequest();
    await PharmacyFullScreenBottomSheet.show(context, const UploadPrescriptionBottomSheet());
    // Both controllers outlive the sheet, so its picked images and instruction are released when it closes.
    pharmacyCheckoutController.clearPrescriptionRequest();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PharmacyCheckoutController>(builder: (pharmacyCheckoutController) {
      return PharmacyFullScreenBottomSheet(
        bottomBar: CustomButton(buttonText: 'continue'.tr, onPressed: pharmacyCheckoutController.pickedPrescriptions.isEmpty ? null : RequestOverviewScreen.show),
        children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('need_medicines_just_upload_your_prescription'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Text(
                'get_the_medicines_you_need_quickly_and_conveniently'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor),
              ),
            ])),
            const SizedBox(width: Dimensions.paddingSizeDefault),
            Image.asset(Images.prescriptionDemo, height: 130),
          ]),
          const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

          const PharmacySectionCard(children: [PrescriptionUploadSection()]),
          const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

          PharmacySectionCard(children: [
            Text('additional_information'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            RichText(text: TextSpan(children: [
              TextSpan(text: 'order_instruction'.tr, style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
              TextSpan(text: ' (${'optional'.tr})', style: robotoRegular.copyWith(color: Theme.of(context).disabledColor)),
            ])),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            const _InstructionSearchField(),
          ]),
        ],
      );
    });
  }
}

class _InstructionSearchField extends StatefulWidget {
  const _InstructionSearchField();

  @override
  State<_InstructionSearchField> createState() => _InstructionSearchFieldState();
}

class _InstructionSearchFieldState extends State<_InstructionSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<String> _matchingInstructions(String search) {
    final String query = search.trim().toLowerCase();
    return AppConstants.deliveryInstructionList.where((String instruction) => instruction.tr.toLowerCase().contains(query)).toList();
  }

  void _pickInstruction(int index) {
    final CheckoutController checkoutController = Get.find<CheckoutController>();
    if(index == checkoutController.selectedInstruction) {
      return;
    }
    // setInstruction toggles, so passing the current pick is how it is cleared.
    checkoutController.setInstruction(index == -1 ? checkoutController.selectedInstruction : index);
  }

  @override
  Widget build(BuildContext context) {
    return TypeAheadField<String>(
      controller: _controller,
      hideOnEmpty: true,
      // The field sits near the bottom, so with the keyboard up the list opens above it.
      autoFlipDirection: true,
      suggestionsCallback: _matchingInstructions,
      builder: (context, controller, focusNode) => CustomTextField(
        controller: controller, focusNode: focusNode, hintText: 'select_your_instruction'.tr, showLabelText: false,
        prefixIcon: Icons.search, inputAction: TextInputAction.done,
        // Typing past a picked option means it is no longer the instruction.
        onChanged: (String _) => _pickInstruction(-1),
      ),
      itemBuilder: (context, instruction) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
        child: Text(instruction.tr, style: robotoRegular),
      ),
      onSelected: (String instruction) {
        _controller.text = instruction.tr;
        _pickInstruction(AppConstants.deliveryInstructionList.indexOf(instruction));
        FocusScope.of(context).unfocus();
      },
    );
  }
}

// SUMMARY
// Full-height bottom sheet for starting a prescription order from the pharmacy home. Lets the
// customer pick up to five prescription images, remove them again and search and pick an optional order
// instruction from the suggested options, and enables Continue once at least one image is added. Opens empty and clears its
// picks again when it closes.
