import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/controllers/necessary_document_controller.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/widgets/document_upload_field.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class EditNecessaryDocumentScreen extends StatefulWidget {
  const EditNecessaryDocumentScreen({super.key});

  @override
  State<EditNecessaryDocumentScreen> createState() => _EditNecessaryDocumentScreenState();
}

class _EditNecessaryDocumentScreenState extends State<EditNecessaryDocumentScreen> {
  static const String _licenseSlot = 'driving_license';
  static const String _identitySlot = 'identity';

  final TextEditingController _licenseNumberController = TextEditingController();
  final TextEditingController _identityNumberController = TextEditingController();
  DateTime? _licenseExpiry;
  DateTime? _identityExpiry;
  String? _identityType;

  @override
  void initState() {
    super.initState();

    final NecessaryDocumentController documentController = Get.find<NecessaryDocumentController>();
    final DocumentRequirements? requirements = documentController.document?.requirements;
    final CustomerDocument? license = documentController.document?.drivingLicense;
    final CustomerDocument? savedIdentity = documentController.document?.identity;
    // One of a type that is no longer on is not edited into the type now offered: the customer fills in a fresh one.
    final CustomerDocument? identity = requirements == null || requirements.identityTypes.contains(savedIdentity?.type) ? savedIdentity : null;

    _licenseNumberController.text = license?.number ?? '';
    _identityNumberController.text = identity?.number ?? '';
    _licenseExpiry = DateConverter.apiStringToDateOrNull(license?.expiryDate);
    _identityExpiry = DateConverter.apiStringToDateOrNull(identity?.expiryDate);
    _identityType = identity?.type ?? requirements?.identityTypes.firstOrNull;

    documentController.prepareEdit(_licenseSlot, license);
    documentController.prepareEdit(_identitySlot, identity);
  }

  @override
  void dispose() {
    _licenseNumberController.dispose();
    _identityNumberController.dispose();
    super.dispose();
  }

  bool get _hasDocuments => Get.find<NecessaryDocumentController>().document?.documents.isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).disabledColor.withValues(alpha: 0.08),
      // Nothing on file is an add, not an edit, and that cannot change while the screen is open.
      appBar: CustomAppBar(
        title: (_hasDocuments ? 'edit_necessary_document' : 'add_necessary_document').tr,
        backButton: true,
      ),
      body: GetBuilder<NecessaryDocumentController>(builder: (documentController) {
        final DocumentRequirements? requirements = documentController.document?.requirements;
        final List<String> identityTypes = requirements?.identityTypes ?? [];

        return Column(children: [

          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(children: [

              if(requirements?.drivingLicenseRequired ?? true)
                _card(context, children: [
                  _heading(context, 'driving_license'.tr, 'provide_your_valid_driving_license_details'.tr),

                  _label(context, 'driving_license_number'.tr),
                  CustomTextField(
                    controller: _licenseNumberController,
                    hintText: 'driving_license_number'.tr,
                    showLabelText: false,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  _label(context, 'expiry_date'.tr),
                  _dateField(context, _licenseExpiry, (date) => setState(() => _licenseExpiry = date)),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  DocumentUploadField(
                    slot: _licenseSlot, title: 'upload_driving_license'.tr,
                    documentController: documentController,
                  ),
                ]),

              if(requirements?.identityRequired ?? true) ...[
                const SizedBox(height: Dimensions.paddingSizeDefault),
                _card(context, children: [
                  _heading(context, 'identity_document'.tr, 'provide_one_valid_document_to_confirm_your_identity'.tr),

                  _label(context, (identityTypes.length == 1 ? 'identity_type' : 'choose_one_identity').tr, required: false),
                  _identityTypeField(context, identityTypes),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  _label(context, 'identity_number'.tr),
                  CustomTextField(
                    controller: _identityNumberController,
                    hintText: 'identity_number'.tr,
                    showLabelText: false,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  _label(context, 'expiry_date'.tr),
                  _dateField(context, _identityExpiry, (date) => setState(() => _identityExpiry = date)),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  DocumentUploadField(
                    slot: _identitySlot, title: 'upload_identity_document'.tr,
                    documentController: documentController,
                  ),
                ]),
              ],

              const SizedBox(height: Dimensions.paddingSizeDefault),
              _savedNote(context),
            ]),
          )),

          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: CustomButton(
              buttonText: (_hasDocuments ? 'update' : 'save').tr,
              radius: Dimensions.radiusDefault,
              isLoading: documentController.isSaving,
              onPressed: () => _update(documentController, requirements),
            ),
          ),
        ]);
      }),
    );
  }

  Widget _savedNote(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? Colors.amber.withValues(alpha: 0.12) : const Color(0xFFFFF1C2),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.info, size: 16, color: Color(0xFFF5A623)),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Text(
          'your_documents_are_saved_securely_for_future_self_drive_rentals'.tr,
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall, height: 1.3,
            color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
          ),
        )),
      ]),
    );
  }

  Widget _card(BuildContext context, {required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _heading(BuildContext context, String title, String subTitle) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),

      Text(subTitle, style: robotoRegular.copyWith(
        fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
      )),
      const SizedBox(height: Dimensions.paddingSizeLarge),
    ]);
  }

  Widget _label(BuildContext context, String label, {bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
      child: RichText(text: TextSpan(children: [
        TextSpan(text: label, style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color,
        )),
        if(required) TextSpan(text: ' *', style: robotoRegular.copyWith(color: Theme.of(context).colorScheme.error)),
      ])),
    );
  }

  Widget _dateField(BuildContext context, DateTime? value, ValueChanged<DateTime> onPicked) {
    return InkWell(
      onTap: () async {
        final DateTime now = DateTime.now();
        // The API refuses an expiry that is not after today, so yesterday is never offered.
        final DateTime firstDate = DateTime(now.year, now.month, now.day + 1);
        final DateTime? picked = await showDatePicker(
          context: context,
          // An already expired document sits before that floor, and the picker rejects an
          // initialDate outside its range — which is the one case the date has to be changed.
          initialDate: value == null || value.isBefore(firstDate) ? firstDate : value,
          firstDate: firstDate,
          lastDate: DateTime(now.year + 30),
        );
        if(picked != null) {
          onPicked(picked);
        }
      },
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
        ),
        child: Row(children: [
          Icon(Icons.calendar_today_outlined, size: 18, color: Theme.of(context).disabledColor),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Text(
            value == null ? 'expiry_date'.tr : DateConverter.formatDayMonthYear(value),
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: value == null ? Theme.of(context).disabledColor : Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _identityTypeField(BuildContext context, List<String> types) {
    // With one type on there is nothing to choose, so it is stated rather than offered in a list of one.
    if(types.length == 1) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall + 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
        ),
        child: Text(types.first.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
      ),
      child: DropdownButton<String>(
        value: types.contains(_identityType) ? _identityType : null,
        hint: Text('choose_one_identity'.tr, style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
        )),
        items: types.map((String type) => DropdownMenuItem<String>(
          value: type,
          child: Text(type.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
        )).toList(),
        onChanged: (String? type) => setState(() => _identityType = type),
        underline: const SizedBox(),
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
      ),
    );
  }

  Future<void> _update(NecessaryDocumentController documentController, DocumentRequirements? requirements) async {
    final bool licenseNeeded = requirements?.drivingLicenseRequired ?? true;
    final bool identityNeeded = requirements?.identityRequired ?? true;

    if(licenseNeeded && !_isComplete(_licenseNumberController.text, _licenseExpiry, _licenseSlot, documentController)) {
      return;
    }
    if(identityNeeded) {
      if(_identityType == null) {
        showCustomSnackBar('choose_one_identity'.tr);
        return;
      }
      if(!_isComplete(_identityNumberController.text, _identityExpiry, _identitySlot, documentController)) {
        return;
      }
    }

    // One document per request, so a licence and an identity are two saves.
    bool saved = true;
    if(licenseNeeded) {
      saved = await documentController.saveDocument(
        slot: _licenseSlot, type: _licenseSlot, number: _licenseNumberController.text.trim(),
        expiryDate: DateConverter.dateToDate(_licenseExpiry!),
      );
    }
    if(saved && identityNeeded) {
      saved = await documentController.saveDocument(
        slot: _identitySlot, type: _identityType!, number: _identityNumberController.text.trim(),
        expiryDate: DateConverter.dateToDate(_identityExpiry!),
      );
    }

    if(saved) {
      await documentController.getNecessaryDocument();
      Get.back();
    }
  }

  bool _isComplete(String number, DateTime? expiry, String slot, NecessaryDocumentController documentController) {
    if(number.trim().isEmpty) {
      showCustomSnackBar('please_fill_up_the_document_number'.tr);
      return false;
    }
    if(expiry == null) {
      showCustomSnackBar('please_select_expiry_date'.tr);
      return false;
    }
    if(documentController.fileCount(slot) == 0) {
      showCustomSnackBar('upload_1_to_4_files_for_the_document'.tr);
      return false;
    }
    return true;
  }
}

// SUMMARY
// Add and edit screen for the customer's rental documents: the licence and identity numbers, their
// expiry dates and the files uploaded for each, saved one document per request, with the identity type
// chosen from the ones the platform has on (stated outright when only one is), and a closing note that
// they are kept for future rentals. Titles itself for whichever of the two it was opened for.
