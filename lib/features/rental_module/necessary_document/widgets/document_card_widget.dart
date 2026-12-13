import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/widgets/document_image_preview_bottom_sheet.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/widgets/expired_document_badge.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DocumentCardWidget extends StatelessWidget {
  final String title;
  final String subTitle;
  final String numberLabel;
  final CustomerDocument document;
  const DocumentCardWidget({
    super.key, required this.title, required this.subTitle, required this.numberLabel, required this.document,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Text(subTitle, style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
            )),
          ])),

          // Waiting for approval is the provider's side of things; only a document that has run out is flagged here.
          if(document.isExpired) ...[
            const SizedBox(width: Dimensions.paddingSizeSmall),
            const ExpiredDocumentBadge(),
          ],
        ]),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        if(document.type != null && document.type != 'driving_license')
          _detailRow(context, 'identity_type'.tr, document.type!.tr),

        _detailRow(context, numberLabel, document.number ?? ''),
        _detailRow(context, 'expiry_date'.tr, document.expiryDate ?? ''),

        if(document.images.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: document.images.length,
              separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeSmall),
              itemBuilder: (context, index) => InkWell(
                onTap: () => Get.bottomSheet(
                  DocumentImagePreviewBottomSheet(images: document.images, initialIndex: index),
                  isScrollControlled: true, ignoreSafeArea: false, backgroundColor: Colors.black,
                ),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  child: CustomImage(image: document.images[index].url ?? '', height: 90, width: 130),
                ),
              ),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
        )),
        const SizedBox(width: Dimensions.paddingSizeDefault),

        Expanded(child: Text(
          value, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
        )),
      ]),
    );
  }
}

// SUMMARY
// One document card on the necessary-document screen: its heading, an Expired label once it has run out, the
// numbers and expiry held against it, and the photographs uploaded for it, which open in a full-screen preview.
