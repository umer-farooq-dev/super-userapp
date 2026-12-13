import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DocumentUploadSourceSheet extends StatelessWidget {
  final VoidCallback onFile;
  final VoidCallback onPhoto;
  const DocumentUploadSourceSheet({super.key, required this.onFile, required this.onPhoto});

  @override
  Widget build(BuildContext context) {
    final Color muted = Theme.of(context).disabledColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeLarge, Dimensions.paddingSizeSmall, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

        Stack(children: [
          Center(child: Container(
            height: 4, width: 40,
            decoration: BoxDecoration(color: muted.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
          )),

          Align(alignment: AlignmentDirectional.centerEnd, child: InkWell(
            onTap: Get.back,
            customBorder: const CircleBorder(),
            child: Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(color: muted.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          )),
        ]),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text('upload_file_or_photo'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Row(children: [
          Expanded(child: _tile(context, Icons.note_add_outlined, 'upload_file'.tr, onFile)),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Expanded(child: _tile(context, Icons.image_outlined, 'upload_photo'.tr, onPhoto)),
        ]),
      ])),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      // The sheet is closed first, so the picker opens over the screen and not over a sheet about to leave.
      onTap: () {
        Get.back();
        onTap();
      },
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        ),
        child: Column(children: [
          Icon(icon, size: 24, color: Theme.of(context).textTheme.bodyLarge?.color),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Text(label, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
        ]),
      ),
    );
  }
}

// SUMMARY
// The bottom sheet that opens from a rental document's upload box, asking whether the customer is adding a file or
// a photo, and handing the choice back once the sheet has closed.
