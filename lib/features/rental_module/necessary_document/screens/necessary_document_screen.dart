import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/controllers/necessary_document_controller.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/screens/edit_necessary_document_screen.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/widgets/document_card_widget.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class NecessaryDocumentScreen extends StatefulWidget {
  const NecessaryDocumentScreen({super.key});

  @override
  State<NecessaryDocumentScreen> createState() => _NecessaryDocumentScreenState();
}

class _NecessaryDocumentScreenState extends State<NecessaryDocumentScreen> {

  @override
  void initState() {
    super.initState();
    Get.find<NecessaryDocumentController>().getNecessaryDocument();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).disabledColor.withValues(alpha: 0.08),
      appBar: CustomAppBar(
        title: 'my_necessary_document'.tr, backButton: true,
        menuWidget: GetBuilder<NecessaryDocumentController>(builder: (documentController) {
          return IconButton(
            onPressed: documentController.isLoading ? null : () => Get.to(() => const EditNecessaryDocumentScreen()),
            icon: Icon(Icons.edit_outlined, color: Theme.of(context).primaryColor),
          );
        }),
      ),
      body: GetBuilder<NecessaryDocumentController>(builder: (documentController) {
        if(documentController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final NecessaryDocumentModel? document = documentController.document;
        final CustomerDocument? license = document?.drivingLicense;
        final CustomerDocument? identity = document?.identity;
        if(license == null && identity == null) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              'no_document_found'.tr,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            TextButton(
              onPressed: () => Get.to(() => const EditNecessaryDocumentScreen()),
              child: Text('upload_document'.tr, style: robotoMedium.copyWith(color: Theme.of(context).primaryColor)),
            ),
          ]));
        }

        // A requirement the customer has not answered yet is asked for here, not left out of the list.
        final bool licenseMissing = license == null && (document?.missing.contains('driving_license') ?? false);
        final bool identityMissing = identity == null && (document?.missing.contains('identity') ?? false);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(spacing: Dimensions.paddingSizeDefault, children: [

            if(license != null)
              DocumentCardWidget(
                title: 'driving_license_information'.tr,
                subTitle: 'your_provided_driving_license_details'.tr,
                numberLabel: 'driving_license_number'.tr,
                document: license,
              ),

            if(licenseMissing)
              _MissingDocumentCard(title: 'driving_license_missing'.tr),

            if(identity != null)
              DocumentCardWidget(
                title: 'identity_document'.tr,
                subTitle: 'your_provided_identity_document_details'.tr,
                numberLabel: 'identity_number'.tr,
                document: identity,
              ),

            if(identityMissing)
              _MissingDocumentCard(title: 'identity_document_missing'.tr),
          ]),
        );
      }),
    );
  }
}

class _MissingDocumentCard extends StatelessWidget {
  final String title;
  const _MissingDocumentCard({required this.title});

  @override
  Widget build(BuildContext context) {
    final Color error = Theme.of(context).colorScheme.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: error.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Icon(Icons.error_outline, size: 22, color: error),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Text(title, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: error))),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        TextButton(
          onPressed: () => Get.to(() => const EditNecessaryDocumentScreen()),
          child: Text('upload_document'.tr, style: robotoMedium.copyWith(color: Theme.of(context).primaryColor)),
        ),
      ]),
    );
  }
}

// SUMMARY
// Shows the documents a customer has on file for renting a vehicle themselves — their driving
// licence and their identity document, each with its numbers, expiry and uploaded photographs, and an
// Expired label when it has run out — and asks for any the platform still requires that are not on file.
